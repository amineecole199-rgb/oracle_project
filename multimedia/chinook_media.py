import oracledb
import json
import os

# 1. Connexion à Oracle 21c XE (XEPDB1)
DB_CONFIG = {
    "user": "chinook",
    "password": os.environ.get("CHINOOK_PWD", "chinook"),
    "dsn": os.environ.get("CHINOOK_DSN", "localhost:1521/XEPDB1")
}

def afficher_catalogue(cursor):
    """Lit la vue légère V_SYNTHESE_MULTIMEDIA_GLOBAL (sans télécharger les octets BLOB)."""
    print("\n--- CATALOGUE MULTIMÉDIA GLOBAL ---")
    cursor.execute("""
        SELECT Source_Table, Entite, Fichier, Mode_Stockage, Taille_Ko, Signature_Hex
        FROM V_SYNTHESE_MULTIMEDIA_GLOBAL
        ORDER BY Source_Table, Entite
    """)
    for row in cursor:
        print(f"[{row[0]:16}] {row[1][:30]:30} | {row[2]:22} | {row[3]:13} | {row[4] or 0:6} Ko | Sig: {row[5]}")

def televerser_pochette_client(cursor, conn, album_id, chemin_local, categorie="POCHETTE"):
    """Envoie un fichier depuis le PC client directement dans un BLOB Oracle via le réseau."""
    nom_fichier = os.path.basename(chemin_local)
    with open(chemin_local, "rb") as f:
        donnees_binaires = f.read()

    # Insertion directe du flux binaire dans la colonne BLOB
    cursor.execute("""
        INSERT INTO Album_Media (AlbumId, Nom_Fichier, Type_Mime, Categorie, Contenu_Blob)
        VALUES (:1, :2, :3, :4, :5)
    """, [album_id, nom_fichier, "image/jpeg", categorie, donnees_binaires])
    
    conn.commit()
    print(f"\n[UPLOAD CLIENT] '{nom_fichier}' ({len(donnees_binaires)} octets) envoyé dans ALBUM_MEDIA.")

def telecharger_facture_pdf(cursor, invoice_id, dossier_sortie):
    """Extrait un BLOB PDF depuis Oracle et l'enregistre sur le disque client."""
    cursor.execute("""
        SELECT Nom_Pdf, Contenu_Pdf
        FROM Invoice_Document
        WHERE InvoiceId = :1
    """, [invoice_id])
    
    row = cursor.fetchone()
    if row and row[1]:
        nom_pdf, lob_pdf = row[0], row[1]
        chemin_sortie = os.path.join(dossier_sortie, f"telecharge_{nom_pdf}")
        
        # lob_pdf.read() lit le flux binaire depuis Oracle
        with open(chemin_sortie, "wb") as f:
            f.write(lob_pdf.read())
        print(f"\n[DOWNLOAD CLIENT] Facture extraite vers : {chemin_sortie}")

def lire_paroles_et_json(cursor, track_id):
    """Lit un CLOB et exploite les métadonnées JSON nativement en Python."""
    cursor.execute("""
        SELECT Paroles, Metadonnees_Json
        FROM Track_Lyrics
        WHERE TrackId = :1
    """, [track_id])
    
    row = cursor.fetchone()
    if row:
        # Lecture du CLOB si retourné comme objet LOB
        texte_clob = row[0].read() if hasattr(row[0], "read") else str(row[0])
        
        # python-oracledb convertit automatiquement les colonnes IS JSON en dict Python
        if isinstance(row[1], dict):
            meta_dict = row[1]
        elif hasattr(row[1], "read"):
            meta_dict = json.loads(row[1].read())
        else:
            meta_dict = json.loads(row[1])

        print(f"\n[CLOB + JSON] Track #{track_id} | Taille paroles : {len(texte_clob)} caractères")
        print(f"Studio : {meta_dict['studio']} | Producteur : {meta_dict['producteur']} | Tempo : {meta_dict['tempo_bpm']} BPM")
if __name__ == "__main__":
    with oracledb.connect(**DB_CONFIG) as conn:
        with conn.cursor() as cursor:
            # 1. Consulter la vue catalogue
            afficher_catalogue(cursor)

            # 2. Télécharger la facture PDF stockée en BLOB vers le dossier media local
            media_dir = os.path.join(os.path.dirname(os.path.abspath(__file__)), "media")
            os.makedirs(media_dir, exist_ok=True)
            telecharger_facture_pdf(cursor, invoice_id=1, dossier_sortie=media_dir)

            # 3. Lire le CLOB et le JSON de la piste #1
            lire_paroles_et_json(cursor, track_id=1)
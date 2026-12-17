-- TEST 1 (AUTORISÉ) : Consultation de la vue catalogue légère
-- Résultat attendu : Affiche les 18 lignes du catalogue multimédia
SELECT Source_Table, Entite, Fichier, Mode_Stockage, Taille_Ko 
FROM CHINOOK.V_SYNTHESE_MULTIMEDIA_GLOBAL;

-- TEST 2 (BLOQUÉ - ORA-00942) : Tentative d'accès direct aux octets bruts (BLOB) d'une table
-- Résultat attendu : ORA-00942: table or view does not exist (aucun accès direct aux tables)
SELECT * FROM CHINOOK.Album_Media;

-- TEST 3 (BLOQUÉ - ORA-00942) : Tentative d'accès aux factures confidentielles
-- Résultat attendu : ORA-00942: table or view does not exist
SELECT * FROM CHINOOK.Invoice_Document;

-- TEST 4 (BLOQUÉ - ORA-06550 / PLS-00201) : Tentative d'exécution d'une procédure d'écriture
-- Résultat attendu : Rejeté car seul role_gestion_media possède le privilège EXECUTE
EXEC CHINOOK.PRC_Ajouter_Media_Album(1, 'cover_album.jpg', 'image/jpeg', 'POCHETTE');
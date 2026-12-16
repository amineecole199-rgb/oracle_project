-- ============================================================================
-- 05_DONNEES_ET_TESTS.SQL : ALIMENTATION COMPLÈTE & VALIDATION
-- Connexion : CHINOOK (XEPDB1)
-- ============================================================================

SET SERVEROUTPUT ON;

-- 1. Nettoyage propre pour rejouabilité
TRUNCATE TABLE Album_Media;
TRUNCATE TABLE Track_Media;
TRUNCATE TABLE Artist_Media;
TRUNCATE TABLE Invoice_Document;
TRUNCATE TABLE Employee_Badge;
TRUNCATE TABLE Track_Lyrics;

-- 2. ALBUM_MEDIA : 4 pochettes réelles (BLOB) + 1 état EMPTY_BLOB()
EXEC PRC_Ajouter_Media_Album(1, 'cover_album.jpg',  'image/jpeg', 'POCHETTE');
EXEC PRC_Ajouter_Media_Album(2, 'cover_album2.jpg', 'image/jpeg', 'POCHETTE');
EXEC PRC_Ajouter_Media_Album(3, 'cover_album3.jpg', 'image/jpeg', 'POCHETTE');
EXEC PRC_Ajouter_Media_Album(4, 'cover_album4.jpg', 'image/jpeg', 'POCHETTE');

INSERT INTO Album_Media (AlbumId, Nom_Fichier, Type_Mime, Categorie, Contenu_Blob)
VALUES (5, 'livret_album5.pdf', 'application/pdf', 'LIVRET_PDF', EMPTY_BLOB());

-- 3. TRACK_MEDIA : 4 extraits audio réels (BFILE) + 1 état NULL
EXEC PRC_Lier_Extrait_Track(1, 'extrait_track.mp3',  'audio/mpeg');
EXEC PRC_Lier_Extrait_Track(2, 'extrait_track2.mp3', 'audio/mpeg');
EXEC PRC_Lier_Extrait_Track(3, 'extrait_track3.mp3', 'audio/mpeg');
EXEC PRC_Lier_Extrait_Track(4, 'extrait_track2.wav', 'audio/wav');

INSERT INTO Track_Media (TrackId, Nom_Fichier, Type_Mime, Categorie, Contenu_Blob)
VALUES (5, 'partition_track5.pdf', 'application/pdf', 'PARTITION_PDF', NULL);

-- 4. ARTIST_MEDIA : Contrat PDF (BLOB), 2 portraits (BLOB), 1 interview (BFILE)
EXEC PRC_Charger_Media_Artiste(1, 'contrat_artiste1.pdf', 'application/pdf', 'CONTRAT_PDF');
EXEC PRC_Charger_Media_Artiste(2, 'photo_profil1.jpg',    'image/jpeg',      'PHOTO');
EXEC PRC_Charger_Media_Artiste(3, 'photo_profil2.jpg',    'image/jpeg',      'PHOTO');

INSERT INTO Artist_Media (ArtistId, Nom_Fichier, Type_Mime, Categorie, Fichier_Bfile)
VALUES (1, 'extrait_track.mp3', 'audio/mpeg', 'INTERVIEW_VIDEO', BFILENAME('DIR_CHINOOK_MEDIA', 'extrait_track.mp3'));

-- 5. INVOICE_DOCUMENT : Facture PDF officielle (BLOB + Signature 25504446)
EXEC PRC_Archiver_Facture_Pdf(1, 'facture_1.pdf');

-- 6. EMPLOYEE_BADGE : 2 badges employés (JPEG FFD8FF & PNG 89504E47)
EXEC PRC_Charger_Badge_Employe(1, 'badge_employe1.jpg', 'image/jpeg');
EXEC PRC_Charger_Badge_Employe(2, 'badge_employe2.png', 'image/png');

-- 7. TRACK_LYRICS : Paroles longues (CLOB > 4000 octets) + Métadonnées JSON
INSERT INTO Track_Lyrics (TrackId, Langue, Paroles, Metadonnees_Json)
VALUES (
    1,
    'EN',
    TO_CLOB('We stand upon the walls of sound, for those about to rock, we salute you! ') ||
    RPAD('Live stadium version recorded with full orchestra and cannons. ', 4500, '.'),
    '{"studio": "Mobile Audio", "producteur": "Robert John Lange", "tempo_bpm": 134, "explicite": false}'
);

COMMIT;

-- 8. Consultation du catalogue complet (17 lignes couvrant les 6 tables)
SELECT * FROM V_SYNTHESE_MULTIMEDIA_GLOBAL ORDER BY Source_Table, Entite;

-- 9. Test d'extraction UTL_FILE sur le serveur
EXEC PRC_Extraire_Media_Album(1, 'pochette_extraite.jpg');
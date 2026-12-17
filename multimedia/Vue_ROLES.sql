-- ============================================================================
-- 04_VUES_ET_DROITS.SQL : VUE CATALOGUE LÉGÈRE & ATTRIBUTION DES PRIVILÈGES
-- Connexion : CHINOOK (XEPDB1)
-- ============================================================================

CREATE OR REPLACE VIEW V_SYNTHESE_MULTIMEDIA_GLOBAL AS
SELECT 'ALBUM_MEDIA' AS Source_Table,
       al.Title AS Entite,
       am.Nom_Fichier AS Fichier,
       am.Categorie AS Type_Contenu,
       CASE
           WHEN am.Contenu_Blob IS NOT NULL AND DBMS_LOB.GETLENGTH(am.Contenu_Blob) > 0 THEN 'BLOB CHARGÉ'
           WHEN am.Contenu_Blob IS NOT NULL THEN 'BLOB VIDE'
           WHEN am.Fichier_Bfile IS NOT NULL THEN 'BFILE EXTERNE'
           ELSE 'NULL'
       END AS Mode_Stockage,
       ROUND(NVL(DBMS_LOB.GETLENGTH(am.Contenu_Blob), DBMS_LOB.GETLENGTH(am.Fichier_Bfile))/1024, 1) AS Taille_Ko,
       RAWTOHEX(DBMS_LOB.SUBSTR(am.Contenu_Blob, 8, 1)) AS Signature_Hex
FROM Album_Media am
JOIN Album al ON al.AlbumId = am.AlbumId
UNION ALL
SELECT 'TRACK_MEDIA' AS Source_Table,
       t.Name AS Entite,
       tm.Nom_Fichier AS Fichier,
       tm.Categorie AS Type_Contenu,
       CASE
           WHEN tm.Fichier_Bfile IS NOT NULL THEN 'BFILE EXTERNE'
           WHEN tm.Contenu_Blob IS NOT NULL THEN 'BLOB CHARGÉ'
           ELSE 'NULL'
       END AS Mode_Stockage,
       ROUND(NVL(DBMS_LOB.GETLENGTH(tm.Fichier_Bfile), DBMS_LOB.GETLENGTH(tm.Contenu_Blob))/1024, 1) AS Taille_Ko,
       RAWTOHEX(DBMS_LOB.SUBSTR(tm.Contenu_Blob, 8, 1)) AS Signature_Hex
FROM Track_Media tm
JOIN Track t ON t.TrackId = tm.TrackId
UNION ALL
SELECT 'ARTIST_MEDIA' AS Source_Table,
       ar.Name AS Entite,
       arm.Nom_Fichier AS Fichier,
       arm.Categorie AS Type_Contenu,
       CASE WHEN arm.Contenu_Blob IS NOT NULL THEN 'BLOB CHARGÉ' ELSE 'BFILE EXTERNE' END AS Mode_Stockage,
       ROUND(NVL(DBMS_LOB.GETLENGTH(arm.Contenu_Blob), DBMS_LOB.GETLENGTH(arm.Fichier_Bfile))/1024, 1) AS Taille_Ko,
       RAWTOHEX(DBMS_LOB.SUBSTR(arm.Contenu_Blob, 8, 1)) AS Signature_Hex
FROM Artist_Media arm
JOIN Artist ar ON ar.ArtistId = arm.ArtistId
UNION ALL
SELECT 'TRACK_LYRICS' AS Source_Table,
       t.Name AS Entite,
       'Paroles (' || tl.Langue || ')' AS Fichier,
       'CLOB + JSON' AS Type_Contenu,
       'CLOB INTERNE' AS Mode_Stockage,
       ROUND(DBMS_LOB.GETLENGTH(tl.Paroles)/1024, 1) AS Taille_Ko,
       NULL AS Signature_Hex
FROM Track_Lyrics tl
JOIN Track t ON t.TrackId = tl.TrackId
UNION ALL
SELECT 'INVOICE_DOCUMENT' AS Source_Table,
       'Facture #' || idoc.InvoiceId AS Entite,
       idoc.Nom_Pdf AS Fichier,
       'FACTURE_PDF' AS Type_Contenu,
       'BLOB CHARGÉ' AS Mode_Stockage,
       ROUND(DBMS_LOB.GETLENGTH(idoc.Contenu_Pdf)/1024, 1) AS Taille_Ko,
       idoc.Signature_Hex AS Signature_Hex
FROM Invoice_Document idoc
UNION ALL
SELECT 'EMPLOYEE_BADGE' AS Source_Table,
       e.FirstName || ' ' || e.LastName AS Entite,
       'Badge #' || eb.BadgeId AS Fichier,
       eb.Type_Mime AS Type_Contenu,
       CASE
           WHEN eb.Photo_Profil IS NOT NULL AND DBMS_LOB.GETLENGTH(eb.Photo_Profil) > 0 THEN 'BLOB CHARGÉ'
           ELSE 'BLOB VIDE'
       END AS Mode_Stockage,
       ROUND(DBMS_LOB.GETLENGTH(eb.Photo_Profil)/1024, 1) AS Taille_Ko,
       RAWTOHEX(DBMS_LOB.SUBSTR(eb.Photo_Profil, 8, 1)) AS Signature_Hex
FROM Employee_Badge eb
JOIN Employee e ON e.EmployeeId = eb.EmployeeId;

--ROLEs ET Privilèges objets sur les rôles (Moindre privilège)

GRANT SELECT ON V_SYNTHESE_MULTIMEDIA_GLOBAL TO role_lecteur_media, role_gestion_media;
GRANT EXECUTE ON PRC_Ajouter_Media_Album   TO role_gestion_media;
GRANT EXECUTE ON PRC_Lier_Extrait_Track    TO role_gestion_media;
GRANT EXECUTE ON PRC_Charger_Media_Artiste TO role_gestion_media;
GRANT EXECUTE ON PRC_Archiver_Facture_Pdf  TO role_gestion_media;
GRANT EXECUTE ON PRC_Charger_Badge_Employe TO role_gestion_media;
GRANT EXECUTE ON PRC_Extraire_Media_Album  TO role_gestion_media;
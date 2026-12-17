-- ============================================================================
-- 03_PROCEDURES_LOB.SQL : PROCÉDURES PL/SQL TRANSACTIONNELLES & UTL_FILE
-- Connexion : CHINOOK (XEPDB1)
-- ============================================================================

-- 1. Charger un média BLOB dans ALBUM_MEDIA
CREATE OR REPLACE PROCEDURE PRC_Ajouter_Media_Album (
    p_album_id    IN Album_Media.AlbumId%TYPE,
    p_nom_fichier IN Album_Media.Nom_Fichier%TYPE,
    p_type_mime   IN Album_Media.Type_Mime%TYPE,
    p_categorie   IN Album_Media.Categorie%TYPE
) AS
    v_bfile BFILE := BFILENAME('DIR_CHINOOK_MEDIA', p_nom_fichier);
    v_blob  BLOB;
    v_doff  INTEGER := 1;
    v_soff  INTEGER := 1;
BEGIN
    IF DBMS_LOB.FILEEXISTS(v_bfile) = 0 THEN
        RAISE_APPLICATION_ERROR(-20002, 'Fichier absent de DIR_CHINOOK_MEDIA : ' || p_nom_fichier);
    END IF;

    INSERT INTO Album_Media (AlbumId, Nom_Fichier, Type_Mime, Categorie, Contenu_Blob)
    VALUES (p_album_id, p_nom_fichier, p_type_mime, UPPER(p_categorie), EMPTY_BLOB())
    RETURNING Contenu_Blob INTO v_blob;

    DBMS_LOB.FILEOPEN(v_bfile, DBMS_LOB.FILE_READONLY);
    DBMS_LOB.LOADBLOBFROMFILE(v_blob, v_bfile, DBMS_LOB.LOBMAXSIZE, v_doff, v_soff);
    DBMS_LOB.FILECLOSE(v_bfile);
END PRC_Ajouter_Media_Album;
/

-- 2. Lier un extrait audio externe BFILE dans TRACK_MEDIA
CREATE OR REPLACE PROCEDURE PRC_Lier_Extrait_Track (
    p_track_id    IN Track_Media.TrackId%TYPE,
    p_nom_fichier IN Track_Media.Nom_Fichier%TYPE,
    p_type_mime   IN Track_Media.Type_Mime%TYPE DEFAULT 'audio/mpeg'
) AS
    v_bfile BFILE := BFILENAME('DIR_CHINOOK_MEDIA', p_nom_fichier);
BEGIN
    IF DBMS_LOB.FILEEXISTS(v_bfile) = 0 THEN
        RAISE_APPLICATION_ERROR(-20002, 'Extrait audio introuvable sur le serveur : ' || p_nom_fichier);
    END IF;

    INSERT INTO Track_Media (TrackId, Nom_Fichier, Type_Mime, Categorie, Fichier_Bfile)
    VALUES (p_track_id, p_nom_fichier, p_type_mime, 'EXTRAIT_AUDIO', v_bfile);
END PRC_Lier_Extrait_Track;
/

-- 3. Charger un média BLOB dans ARTIST_MEDIA
CREATE OR REPLACE PROCEDURE PRC_Charger_Media_Artiste (
    p_artist_id   IN Artist_Media.ArtistId%TYPE,
    p_nom_fichier IN Artist_Media.Nom_Fichier%TYPE,
    p_type_mime   IN Artist_Media.Type_Mime%TYPE,
    p_categorie   IN Artist_Media.Categorie%TYPE
) AS
    v_bfile BFILE := BFILENAME('DIR_CHINOOK_MEDIA', p_nom_fichier);
    v_blob  BLOB;
    v_doff  INTEGER := 1;
    v_soff  INTEGER := 1;
BEGIN
    IF DBMS_LOB.FILEEXISTS(v_bfile) = 0 THEN
        RAISE_APPLICATION_ERROR(-20002, 'Fichier absent de DIR_CHINOOK_MEDIA : ' || p_nom_fichier);
    END IF;

    INSERT INTO Artist_Media (ArtistId, Nom_Fichier, Type_Mime, Categorie, Contenu_Blob)
    VALUES (p_artist_id, p_nom_fichier, p_type_mime, UPPER(p_categorie), EMPTY_BLOB())
    RETURNING Contenu_Blob INTO v_blob;

    DBMS_LOB.FILEOPEN(v_bfile, DBMS_LOB.FILE_READONLY);
    DBMS_LOB.LOADBLOBFROMFILE(v_blob, v_bfile, DBMS_LOB.LOBMAXSIZE, v_doff, v_soff);
    DBMS_LOB.FILECLOSE(v_bfile);
END PRC_Charger_Media_Artiste;
/

-- 4. Archiver une facture PDF en BLOB avec signature hexadécimale
CREATE OR REPLACE PROCEDURE PRC_Archiver_Facture_Pdf (
    p_invoice_id IN Invoice_Document.InvoiceId%TYPE,
    p_nom_pdf    IN Invoice_Document.Nom_Pdf%TYPE
) AS
    v_bfile BFILE := BFILENAME('DIR_CHINOOK_MEDIA', p_nom_pdf);
    v_blob  BLOB;
    v_doff  INTEGER := 1;
    v_soff  INTEGER := 1;
BEGIN
    IF DBMS_LOB.FILEEXISTS(v_bfile) = 0 THEN
        RAISE_APPLICATION_ERROR(-20002, 'PDF absent de DIR_CHINOOK_MEDIA : ' || p_nom_pdf);
    END IF;

    INSERT INTO Invoice_Document (InvoiceId, Nom_Pdf, Contenu_Pdf)
    VALUES (p_invoice_id, p_nom_pdf, EMPTY_BLOB())
    RETURNING Contenu_Pdf INTO v_blob;

    DBMS_LOB.FILEOPEN(v_bfile, DBMS_LOB.FILE_READONLY);
    DBMS_LOB.LOADBLOBFROMFILE(v_blob, v_bfile, DBMS_LOB.LOBMAXSIZE, v_doff, v_soff);
    DBMS_LOB.FILECLOSE(v_bfile);

    UPDATE Invoice_Document
    SET Signature_Hex = RAWTOHEX(DBMS_LOB.SUBSTR(v_blob, 8, 1))
    WHERE InvoiceId = p_invoice_id;
END PRC_Archiver_Facture_Pdf;
/

-- 5. Charger un badge employé BLOB dans EMPLOYEE_BADGE
CREATE OR REPLACE PROCEDURE PRC_Charger_Badge_Employe (
    p_employee_id IN Employee_Badge.EmployeeId%TYPE,
    p_nom_fichier IN VARCHAR2,
    p_type_mime   IN Employee_Badge.Type_Mime%TYPE
) AS
    v_bfile BFILE := BFILENAME('DIR_CHINOOK_MEDIA', p_nom_fichier);
    v_blob  BLOB;
    v_doff  INTEGER := 1;
    v_soff  INTEGER := 1;
BEGIN
    IF DBMS_LOB.FILEEXISTS(v_bfile) = 0 THEN
        RAISE_APPLICATION_ERROR(-20002, 'Badge introuvable dans DIR_CHINOOK_MEDIA : ' || p_nom_fichier);
    END IF;

    INSERT INTO Employee_Badge (EmployeeId, Photo_Profil, Type_Mime, Date_Expiration)
    VALUES (p_employee_id, EMPTY_BLOB(), p_type_mime, ADD_MONTHS(SYSDATE, 24))
    RETURNING Photo_Profil INTO v_blob;

    DBMS_LOB.FILEOPEN(v_bfile, DBMS_LOB.FILE_READONLY);
    DBMS_LOB.LOADBLOBFROMFILE(v_blob, v_bfile, DBMS_LOB.LOBMAXSIZE, v_doff, v_soff);
    DBMS_LOB.FILECLOSE(v_bfile);
END PRC_Charger_Badge_Employe;
/

-- 6. Extraire un BLOB d'ALBUM_MEDIA vers le disque serveur via UTL_FILE
CREATE OR REPLACE PROCEDURE PRC_Extraire_Media_Album (
    p_media_id   IN Album_Media.MediaId%TYPE,
    p_nom_sortie IN VARCHAR2
) AS
    v_blob BLOB;
    v_out  UTL_FILE.FILE_TYPE;
    v_buf  RAW(32767);
    v_qte  BINARY_INTEGER;
    v_pos  INTEGER := 1;
    v_len  INTEGER;
BEGIN
    SELECT Contenu_Blob INTO v_blob FROM Album_Media WHERE MediaId = p_media_id;
    IF v_blob IS NULL OR DBMS_LOB.GETLENGTH(v_blob) = 0 THEN
        RAISE_APPLICATION_ERROR(-20003, 'Aucun octet BLOB à extraire pour MediaId = ' || p_media_id);
    END IF;

    v_len := DBMS_LOB.GETLENGTH(v_blob);
    v_out := UTL_FILE.FOPEN('DIR_CHINOOK_MEDIA', p_nom_sortie, 'wb', 32767);

    WHILE v_pos <= v_len LOOP
        v_qte := 32767;
        DBMS_LOB.READ(v_blob, v_qte, v_pos, v_buf);
        UTL_FILE.PUT_RAW(v_out, v_buf, TRUE);
        v_pos := v_pos + v_qte;
    END LOOP;

    UTL_FILE.FCLOSE(v_out);
    DBMS_OUTPUT.PUT_LINE('Extraction réussie : ' || v_len || ' octets -> ' || p_nom_sortie);
END PRC_Extraire_Media_Album;
/
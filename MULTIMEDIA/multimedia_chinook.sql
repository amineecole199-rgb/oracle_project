-- =============================================================================
-- VOLET 4 : BASES DE DONNEES MULTIMEDIA (BLOB, CLOB, BFILE & DBMS_LOB)
-- Projet : SGBD Oracle 21c XE - Base Chinook (XEPDB1)
-- =============================================================================

SET SERVEROUTPUT ON;
SET LINESIZE 200 PAGESIZE 100;

-- 1. Nettoyage si la table existe deja
BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE MEDIA_ALBUM PURGE';
EXCEPTION
  WHEN OTHERS THEN NULL;
END;
/

-- 2. Creation de la table multimedia liee a Album (Chinook)
--    - pochette_blob : image binaire stockee en base (SecureFile BLOB)
--    - biographie    : texte long (CLOB)
--    - fichier_ext   : pointeur externe en lecture seule (BFILE)
CREATE TABLE MEDIA_ALBUM (
  media_id      NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  album_id      NUMBER(10) NOT NULL REFERENCES Album(AlbumId),
  titre_media   VARCHAR2(120),
  mime_type     VARCHAR2(50),
  pochette_blob BLOB,
  biographie    CLOB,
  fichier_ext   BFILE,
  date_ajout    DATE DEFAULT SYSDATE
) LOB (pochette_blob) STORE AS SECUREFILE;

-- 3. Procedure de chargement d'un fichier binaire dans le BLOB via DBMS_LOB
CREATE OR REPLACE PROCEDURE pr_charger_pochette (
  p_album_id    IN NUMBER,
  p_titre       IN VARCHAR2,
  p_mime        IN VARCHAR2,
  p_dir_name    IN VARCHAR2,
  p_filename    IN VARCHAR2,
  p_bio         IN CLOB
) IS
  v_bfile  BFILE := BFILENAME(p_dir_name, p_filename);
  v_blob   BLOB;
  v_dest   INTEGER := 1;
  v_src    INTEGER := 1;
BEGIN
  -- Insertion initiale avec un BLOB vide (EMPTY_BLOB) + pointeur BFILE
  INSERT INTO MEDIA_ALBUM (album_id, titre_media, mime_type, pochette_blob, biographie, fichier_ext)
  VALUES (p_album_id, p_titre, p_mime, EMPTY_BLOB(), p_bio, v_bfile)
  RETURNING pochette_blob INTO v_blob;

  -- Ouverture du fichier externe et chargement binaire dans le BLOB
  DBMS_LOB.FILEOPEN(v_bfile, DBMS_LOB.FILE_READONLY);
  DBMS_LOB.LOADBLOBFROMFILE(
    dest_lob    => v_blob,
    src_bfile   => v_bfile,
    amount      => DBMS_LOB.GETLENGTH(v_bfile),
    dest_offset => v_dest,
    src_offset  => v_src
  );
  DBMS_LOB.FILECLOSE(v_bfile);
  COMMIT;

  DBMS_OUTPUT.PUT_LINE('Media charge : ' || p_filename || ' (' || DBMS_LOB.GETLENGTH(v_blob) || ' octets)');
EXCEPTION
  WHEN OTHERS THEN
    IF DBMS_LOB.FILEISOPEN(v_bfile) = 1 THEN
      DBMS_LOB.FILECLOSE(v_bfile);
    END IF;
    RAISE;
END pr_charger_pochette;
/

-- 4. Fonction utilitaire : taille d'un media BLOB en Ko
CREATE OR REPLACE FUNCTION fn_taille_media_ko(p_media_id IN NUMBER) RETURN NUMBER IS
  v_len NUMBER := 0;
BEGIN
  SELECT NVL(DBMS_LOB.GETLENGTH(pochette_blob), 0)
  INTO v_len
  FROM MEDIA_ALBUM
  WHERE media_id = p_media_id;
  RETURN ROUND(v_len / 1024, 2);
END fn_taille_media_ko;
/

-- 5. Test reel : chargement d'une pochette PNG dans MEDIA_ALBUM (AlbumId = 1)
EXEC pr_charger_pochette(1, 'Pochette AC/DC - For Those About To Rock', 'image/png', 'DIR_BACKUP', 'pochette_album1.png', 'Album mythique de hard rock sorti en 1981 par AC/DC, contenant 10 morceaux.');

-- 6. Verification des metadonnees et tailles LOB (BLOB, CLOB, BFILE)
COLUMN titre_media FORMAT A42
COLUMN mime_type   FORMAT A12
SELECT m.media_id,
       m.album_id,
       m.titre_media,
       m.mime_type,
       DBMS_LOB.GETLENGTH(m.pochette_blob) AS blob_octets,
       DBMS_LOB.GETLENGTH(m.biographie)    AS clob_chars,
       DBMS_LOB.FILEEXISTS(m.fichier_ext)  AS bfile_existe
FROM MEDIA_ALBUM m;

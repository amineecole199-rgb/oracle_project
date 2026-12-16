-- ============================================================================
-- ÉTAPE 0 : CRÉATION DU DIRECTORY ORACLE (À exécuter en SYSDBA sur XEPDB1)
-- Prérequis Docker : avoir copié le dossier media/ dans /opt/oracle/chinook_media
-- ============================================================================
ALTER SESSION SET CONTAINER = XEPDB1;

CREATE OR REPLACE DIRECTORY DIR_CHINOOK_MEDIA AS '/opt/oracle/chinook_media';
GRANT READ, WRITE ON DIRECTORY DIR_CHINOOK_MEDIA TO chinook;
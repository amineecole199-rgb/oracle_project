-- ============================================================================
-- ÉTAPE 0 : CRÉATION DU DIRECTORY ORACLE (À exécuter en SYSDBA sur XEPDB1)
-- Prérequis : copier le contenu du dossier media/ dans C:\app\chinook_media
-- ============================================================================
ALTER SESSION SET CONTAINER = XEPDB1;

CREATE OR REPLACE DIRECTORY DIR_CHINOOK_MEDIA AS 'C:\app\chinook_media';
GRANT READ, WRITE ON DIRECTORY DIR_CHINOOK_MEDIA TO chinook;
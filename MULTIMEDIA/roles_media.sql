-- Roles multimedia et comptes de test (a executer en SYSDBA, avant Vue_ROLES.sql)
ALTER SESSION SET CONTAINER = XEPDB1;

CREATE ROLE role_lecteur_media;
CREATE ROLE role_gestion_media;

-- Comptes de demonstration (mots de passe de test uniquement)
CREATE USER lecteur1 IDENTIFIED BY lecteur1;
CREATE USER gestion1 IDENTIFIED BY gestion1;
GRANT CREATE SESSION TO lecteur1, gestion1;
GRANT role_lecteur_media TO lecteur1;
GRANT role_gestion_media TO gestion1;

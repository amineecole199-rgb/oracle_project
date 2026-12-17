-- Test de recuperation, etape 3 (SYSDBA) : la ligne saisie apres la sauvegarde doit revenir
alter session set container=XEPDB1;
alter tablespace TBS_CHINOOK online;
select count(*) as lignes_apres from chinook.test_rman;
drop table chinook.test_rman purge;
exit

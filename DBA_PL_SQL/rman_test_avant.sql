-- Test de recuperation, etape 1 (SYSDBA), APRES une sauvegarde RMAN
alter session set container=XEPDB1;
create table chinook.test_rman (moment date) tablespace TBS_CHINOOK;
insert into chinook.test_rman values (sysdate);
commit;
select count(*) as lignes_avant from chinook.test_rman;
alter tablespace TBS_CHINOOK offline immediate;
exit

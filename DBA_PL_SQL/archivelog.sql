-- Passage de la base en mode ARCHIVELOG (SYSDBA). Redemarre l'instance : a faire une seule fois.
alter system set db_recovery_file_dest_size=20G scope=both;
alter system set db_recovery_file_dest='C:\app\fra_chinook' scope=both;
shutdown immediate
startup mount
alter database archivelog;
alter database open;
alter pluggable database all open;
alter pluggable database xepdb1 save state;
archive log list

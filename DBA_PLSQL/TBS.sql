create Tablespace TBS_CHINOOK 
datafile 'tbs_chinook001.dbf'
SIZE 50M autoextend on next 10M 
maxsize 200M ;

alter user manager_1 
default Tablespace TBS_CHINOOK 
quota 10M on TBS_CHINOOK ;
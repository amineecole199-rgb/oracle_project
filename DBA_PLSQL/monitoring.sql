select d.Tablespace_name,
       round(d.taille_mo, 2) as "Taille (Mo)",
       round(nvl(f.libre_mo, 0), 2) as "Libre (Mo)"
from (select tablespace_name, sum(bytes)/1024/1024 as taille_mo
      from DBA_DATA_FILES
      group by tablespace_name) d
left join (select tablespace_name, sum(bytes)/1024/1024 as libre_mo
           from DBA_FREE_SPACE
           group by tablespace_name) f
on d.tablespace_name = f.tablespace_name;

select sid, serial#, username, status from v$session
where type != 'BACKGROUND';

select grantee, owner, table_name, privilege from dba_tab_privs
where grantee IN ('CAISSIER', 'SUPERVISEUR');

connect / as sysdba ;
alter session set  container = XEPDB1 ;
show con_name ; 


create role caissier ;
grant create session to caissier ;
grant  select on chinook.Customer  to caissier  ;
grant select on chinook.Invoice to caissier;
grant select on chinook.InvoiceLine to caissier;
grant select on chinook.Track to caissier; 

create User amine no authentication;--ne possede pas de  schema . 
grant create session to amine;

create User caisse_1 identified by chinook ;
grant create session to caisse_1 ;
grant caissier to caisse_1;



connect / as sysdba 
alter session set  container = XEPDB1 ;
show con_name ; 


create role caissier ;
grant create session to caissier ;
grant select on chinook.Invoice to caissier;
grant select on chinook.InvoiceLine to caissier;
grant select on chinook.Track to caissier; 
GRANT select on chinook.VUE_CLIENTS_CAISSE to caissier;



create role superviseur  ;
grant create session to superviseur ;
grant select on chinook.employee to superviseur ; 

grant create session to amine;
grant dba to amine ;

grant create session to caisse_1 ;
grant caissier to caisse_1;

grant create session to chaimae;
grant dba to chaimae;

grant create session to hanae;
grant dba to hanae;


alter user caisse_1 Profile prof_caisse;

-- manager_1 : connexion, creation de tables dans son quota et role superviseur
grant create session, create table to manager_1;
grant superviseur to manager_1;

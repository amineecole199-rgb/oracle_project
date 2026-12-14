connect chinook/chinook@localhost:1521/XEPDB1

create or replace view VUE_CLIENTS_CAISSE as
select CustomerId, firstname, lastname, city
from chinook.customer;

create ot replace synonym VUE_CLIENTS_CAISSE 
for chinook.VUE_CLIENTS_CAISSE; 
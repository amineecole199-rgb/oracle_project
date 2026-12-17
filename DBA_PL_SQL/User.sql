create user manager_1 identified by chinook;
create User caisse_1 identified by chinook;

create User amine no authentication;-- ne possede pas de schema
create user chaimae identified by chaimae
password expire;

create user hanae identified by hanae
password expire;

create profile PROF_CAISSE LIMIT
FAILED_login_attempts 3
sessions_per_user 2
password_lock_time 90;

alter user caisse_1 profile PROF_CAISSE;

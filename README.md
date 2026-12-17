# Guide de référence — Projet SGBD Oracle (Chinook)

Ce guide récapitule les outils, commandes, vues du dictionnaire Oracle et tables utilisés dans le projet.

---

## 1. Outils & Environnement
- **SGBD** : Oracle Database 21c Express Edition (`ORACLE_SID=XE`, PDB `XEPDB1`)
- **Client CLI** : `sqlplus` (exécution de scripts `@fichier.sql`, formatage via `login.sql`)
- **Commandes SQL\*Plus utiles** :
  - `CONNECT / AS SYSDBA` ou `CONN user/mdp@localhost:1521/XEPDB1`
  - `SHOW USER` / `SHOW CON_NAME`
  - `ALTER SESSION SET CONTAINER = XEPDB1;`
  - `ALTER SESSION SET CURRENT_SCHEMA = CHINOOK;`
  - `SET SERVEROUTPUT ON;` (afficher `DBMS_OUTPUT.PUT_LINE`)
  - `DESC nom_table` (voir les colonnes d'une table ou vue)
  - `SPOOL fichier.txt` / `SPOOL OFF` (enregistrer les sorties)

---

## 2. Vues du dictionnaire de données utilisées

### Recherche & Aide intégrée
| Vue | Utilité |
| :--- | :--- |
| `DICT` (`DICTIONARY`) | Chercher des vues système par mot-clé (`WHERE table_name LIKE '%ROLE%'`) |
| `DICT_COLUMNS` | Voir la description des colonnes d'une vue |

### Utilisateurs, Rôles & Privilèges
| Vue | Utilité |
| :--- | :--- |
| `DBA_USERS` | Lister les comptes utilisateurs, leur statut (`OPEN`, `LOCKED`, `EXPIRED`) et `DEFAULT_TABLESPACE` |
| `DBA_ROLES` | Lister tous les rôles existants |
| `DBA_ROLE_PRIVS` | Voir quels rôles sont attribués à quel utilisateur |
| `DBA_SYS_PRIVS` | Voir les privilèges système (`CREATE SESSION`, `DBA`, etc.) |
| `DBA_TAB_PRIVS` | Voir les privilèges sur les tables/vues (`SELECT`, `UPDATE`, etc.) |

### Tablespaces & Stockage
| Vue | Utilité |
| :--- | :--- |
| `DBA_DATA_FILES` | Fichiers `.dbf` et taille allouée (`BYTES`) de chaque tablespace |
| `DBA_FREE_SPACE` | Espace libre disponible par tablespace |
| `DBA_TABLESPACES` / `USER_TABLESPACES` | Propriétés des tablespaces (`BLOCK_SIZE`, statut) |
| `USER_TS_QUOTAS` / `DBA_TS_QUOTAS` | Quotas et espace utilisé par utilisateur |

### Schémas, Tables & Sessions en direct
| Vue | Utilité |
| :--- | :--- |
| `DBA_TABLES` / `ALL_TABLES` / `USER_TABLES` | Lister les tables (toute la base / accessibles / du compte courant) |
| `DBA_OBJECTS` | Lister tous les objets d'un schéma (`TABLE`, `VIEW`, `PROCEDURE`...) |
| `V$SESSION` | Voir les sessions actives (`SID`, `SERIAL#`, `USERNAME`, `STATUS`) |
| `V$PDBS` | Lister les bases pluggables (PDB) et leur état (`READ WRITE`) |

---

## 3. Tables du schéma `CHINOOK` utilisées
- **`Customer`** : clients (`CustomerId`, `FirstName`, `LastName`, `City`, `Country`, `Email`, `SupportRepId`)
- **`Invoice`** : factures (`InvoiceId`, `CustomerId`, `InvoiceDate`, `BillingCountry`, `Total`)
- **`InvoiceLine`** : lignes de facture (`InvoiceLineId`, `InvoiceId`, `TrackId`, `UnitPrice`, `Quantity`)
- **`Track`** : morceaux (`TrackId`, `Name`, `AlbumId`, `GenreId`, `Milliseconds`, `UnitPrice`)
- **`Genre`** : genres musicaux (`GenreId`, `Name`)
- **`Employee`** : employés (`EmployeeId`, `FirstName`, `LastName`, `Title`)

---

## 4. Architecture & Fichiers du projet (`DBA_PLSQL/`)

| Fichier | Rôle | Sortie enregistrée |
| :--- | :--- | :--- |
| [User.sql](DBA_PLSQL/User.sql) | Création des utilisateurs (`manager_1`, `caisse_1`, `amine`, `chaimae`, `hanae`) et du profil `PROF_CAISSE` | [User_output.txt](DBA_PLSQL/outputs/User_output.txt) |
| [TBS.sql](DBA_PLSQL/TBS.sql) | Création du tablespace `TBS_CHINOOK` (`50M`, `AUTOEXTEND`) et quota `10M` pour `manager_1` | [TBS_output.txt](DBA_PLSQL/outputs/TBS_output.txt) |
| [vues.sql](DBA_PLSQL/vues.sql) | Création de la vue `CHINOOK.VUE_CLIENTS_CAISSE` (sans données sensibles) | [vues_output.txt](DBA_PLSQL/outputs/vues_output.txt) |
| [roles.sql](DBA_PLSQL/roles.sql) | Création des rôles `caissier`, `superviseur` et attribution des privilèges | [roles_output.txt](DBA_PLSQL/outputs/roles_output.txt) |
| [monitoring.sql](DBA_PLSQL/monitoring.sql) | Audit : taille/espace libre des tablespaces, sessions actives, droits des rôles | [monitoring_output.txt](DBA_PLSQL/outputs/monitoring_output.txt) |
| [plsql.sql](DBA_PLSQL/plsql.sql) | Blocs PL/SQL (`FOR`, `IF/ELSIF`, `NO_DATA_FOUND`) et procédure `augmenter_prix` (`SQL%ROWCOUNT`) | — |
| [requettes_select.sql](DBA_PLSQL/requettes_select.sql) | Requêtes SQL `SELECT` d'exploration sur Chinook | — |

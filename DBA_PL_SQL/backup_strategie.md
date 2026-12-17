# Stratégie de Sauvegarde Logique — Oracle Data Pump (`expdp` / `impdp`)

## 1. Objectif
Mettre en place une **sauvegarde logique** complète du schéma `CHINOOK` dans la PDB `XEPDB1` à l'aide d'**Oracle Data Pump (`expdp`)** :
- Sauvegarde les **tables, données, vues, index, contraintes et privilèges** dans un fichier portable `.dmp` accompagné d'un journal `.log`.
- Complète la **sauvegarde physique (`RMAN`, section 6)** (qui sauvegarde les fichiers `.dbf` bruts pour reprise après panne matérielle).

---

## 2. Préparation du répertoire de sauvegarde

### 2.1 Création du dossier physique (Windows)
Créer un dossier hors de `C:\Users\...` afin que le service Windows `OracleServiceXE` dispose des droits d'écriture :
```bat
mkdir C:\app\backup_chinook
```

### 2.2 Déclaration du `DIRECTORY` dans Oracle (`SYSDBA` sur `XEPDB1`)
```sql
CONNECT / AS SYSDBA
ALTER SESSION SET CONTAINER = XEPDB1;

CREATE OR REPLACE DIRECTORY DIR_BACKUP AS 'C:\app\backup_chinook';
GRANT READ, WRITE ON DIRECTORY DIR_BACKUP TO chinook;
```

**Vérification :**
```sql
SELECT directory_name, directory_path
FROM dba_directories
WHERE directory_name = 'DIR_BACKUP';
```

---

## 3. Exécution de l'export (`expdp`)

Commande exécutée dans PowerShell *(en dehors de SQL\*Plus)* :
```bat
expdp chinook/chinook@localhost:1521/XEPDB1 schemas=CHINOOK directory=DIR_BACKUP dumpfile=chinook_backup.dmp logfile=chinook_export.log
```

### Sortie réelle obtenue (03/12/2026)
```text
Connecté à : Oracle Database 21c Express Edition Release 21.0.0.0.0 - Production
Démarrage de "CHINOOK"."SYS_EXPORT_SCHEMA_01" : chinook/********@localhost:1521/XEPDB1
  schemas=CHINOOK directory=DIR_BACKUP dumpfile=chinook_backup.dmp logfile=chinook_export.log

. . export : "CHINOOK"."TRACK"                           240.4 KB    3503 lignes
. . export : "CHINOOK"."PLAYLISTTRACK"                   98.76 KB    8715 lignes
. . export : "CHINOOK"."INVOICELINE"                     54.28 KB    2240 lignes
. . export : "CHINOOK"."INVOICE"                         35.70 KB     412 lignes
. . export : "CHINOOK"."ALBUM"                           17.81 KB     347 lignes
. . export : "CHINOOK"."CUSTOMER"                        16.98 KB      59 lignes
. . export : "CHINOOK"."ARTIST"                          13.42 KB     275 lignes
. . export : "CHINOOK"."EMPLOYEE"                        12.22 KB       8 lignes
. . export : "CHINOOK"."GENRE"                           5.882 KB      25 lignes
. . export : "CHINOOK"."PLAYLIST"                        5.835 KB      18 lignes
. . export : "CHINOOK"."MEDIATYPE"                       5.617 KB       5 lignes

Table maître "CHINOOK"."SYS_EXPORT_SCHEMA_01" chargée/déchargée avec succès
******************************************************************************
L'ensemble de fichiers dump de CHINOOK.SYS_EXPORT_SCHEMA_01 est :
  C:\APP\BACKUP_CHINOOK\CHINOOK_BACKUP.DMP
L'exécution du travail "CHINOOK"."SYS_EXPORT_SCHEMA_01" a abouti à Jeu. Déc. 3 16:44:01 2026 elapsed 0 00:00:34
```
- **Résultat** : 11 tables + vues + index + contraintes exportés en **34 secondes**.
- **Fichiers générés** : `C:\app\backup_chinook\chinook_backup.dmp` et `C:\app\backup_chinook\chinook_export.log`.

---

## 4. Procédure de restauration (`impdp`)
Pour restaurer le schéma `CHINOOK` à partir du fichier `.dmp` :
```bat
impdp chinook/chinook@localhost:1521/XEPDB1 schemas=CHINOOK directory=DIR_BACKUP dumpfile=chinook_backup.dmp logfile=chinook_import.log table_exists_action=REPLACE
```

---

## 5. Problèmes rencontrés et résolutions (Retour d'expérience)

| Erreur | Cause | Solution appliquée |
| :--- | :--- | :--- |
| `ORA-01031: privilèges insuffisants` | `CREATE DIRECTORY` exécuté en tant que `CHINOOK`. | Connexion en `SYSDBA` puis `ALTER SESSION SET CONTAINER = XEPDB1;`. |
| `ORA-39070` / `ORA-29283` *(ouverture du fichier journal impossible)* | Chemin erroné (`DDFA DRA RSK` sans tiret) et dossier sous `C:\Users\...\Desktop` inaccessible au service `OracleServiceXE`. | Création du dossier `C:\app\backup_chinook` et mise à jour de `DIR_BACKUP`. |

---

## 6. Sauvegarde physique RMAN (mode ARCHIVELOG)

La base est en mode **ARCHIVELOG** depuis le 17/12/2026 ; les sauvegardes et archives sont dans `C:\app\fra_chinook` (limite 20 Go).

| Étape | Commande (depuis `DBA_PL_SQL`) |
| :--- | :--- |
| Activation (une seule fois, redémarre la base) | `sqlplus / as sysdba @archivelog.sql` |
| Sauvegarde complète + vérification | `rman target / @rman_backup.rman` |
| Test de récupération, étape 1 | `sqlplus / as sysdba @rman_test_avant.sql` |
| Test de récupération, étape 2 | `rman target / @rman_test_restore.rman` |
| Test de récupération, étape 3 | `sqlplus / as sysdba @rman_test_apres.sql` |

Test réalisé le 17/12/2026 : une ligne saisie **après** la sauvegarde a été retrouvée après restauration du tablespace `TBS_CHINOOK`.

À surveiller : si `C:\app\fra_chinook` atteint sa limite, la base se bloque. Relancer la sauvegarde (elle supprime les fichiers obsolètes).

-- =============================================================================
-- CONFIGURATION GLOBALE SQL*PLUS & FORMATAGE CHINOOK
-- =============================================================================

-- 1. Paramètres d'affichage de l'environnement SQL*Plus
SET LINESIZE 400
SET PAGESIZE 100
SET TRIMSPOOL ON
SET TRIMOUT ON
SET FEEDBACK ON
SET TAB OFF
SET COLSEP " | "

-- Formatage des dates et nombres de la session
ALTER SESSION SET NLS_DATE_FORMAT = 'YYYY-MM-DD';
ALTER SESSION SET NLS_NUMERIC_CHARACTERS = '.,';

-- =============================================================================
-- 2. Formatage des Identifiants (Clés primaires / étrangères)
-- =============================================================================
COLUMN EmployeeId    FORMAT 9999    HEADING "ID Emp"
COLUMN CustomerId    FORMAT 9999    HEADING "ID Clt"
COLUMN TrackId       FORMAT 99999   HEADING "ID Trk"
COLUMN AlbumId       FORMAT 9999    HEADING "ID Alb"
COLUMN ArtistId      FORMAT 9999    HEADING "ID Art"
COLUMN InvoiceId     FORMAT 99999   HEADING "ID Fact"
COLUMN InvoiceLineId FORMAT 999999  HEADING "ID Lig"
COLUMN GenreId       FORMAT 9999    HEADING "ID Gnr"
COLUMN MediaTypeId   FORMAT 9999    HEADING "ID Med"
COLUMN PlaylistId    FORMAT 9999    HEADING "ID Pl"
COLUMN ReportsTo     FORMAT 9999    HEADING "Chef ID"
COLUMN SupportRepId  FORMAT 9999    HEADING "Support"

-- =============================================================================
-- 3. Formatage des Noms, Titres et Textes
-- =============================================================================
COLUMN Name          FORMAT A25 TRUNCATED HEADING "Nom / Titre"
COLUMN Title         FORMAT A22 TRUNCATED HEADING "Titre / Poste"
COLUMN Composer      FORMAT A20 TRUNCATED HEADING "Compositeur"
COLUMN FirstName     FORMAT A12 TRUNCATED HEADING "Prenom"
COLUMN LastName      FORMAT A12 TRUNCATED HEADING "Nom"
COLUMN Company       FORMAT A18 TRUNCATED HEADING "Societe"

-- =============================================================================
-- 4. Formatage des Coordonnées (Adresses, Villes, Contacts)
-- =============================================================================
COLUMN Address           FORMAT A20 TRUNCATED HEADING "Adresse"
COLUMN BillingAddress    FORMAT A20 TRUNCATED HEADING "Adr Facturation"
COLUMN City              FORMAT A12 TRUNCATED HEADING "Ville"
COLUMN BillingCity       FORMAT A12 TRUNCATED HEADING "Ville Fact"
COLUMN State             FORMAT A6  TRUNCATED HEADING "Etat"
COLUMN BillingState      FORMAT A6  TRUNCATED HEADING "Etat Fact"
COLUMN Country           FORMAT A12 TRUNCATED HEADING "Pays"
COLUMN BillingCountry    FORMAT A12 TRUNCATED HEADING "Pays Fact"
COLUMN PostalCode        FORMAT A10 TRUNCATED HEADING "Code Postal"
COLUMN BillingPostalCode FORMAT A10 TRUNCATED HEADING "CP Fact"
COLUMN Phone             FORMAT A16 TRUNCATED HEADING "Telephone"
COLUMN Fax               FORMAT A16 TRUNCATED HEADING "Fax"
COLUMN Email             FORMAT A25 TRUNCATED HEADING "Email"

-- =============================================================================
-- 5. Formatage des Valeurs Numériques & Financières
-- =============================================================================
COLUMN Total         FORMAT 990.99       HEADING "Total ($)"
COLUMN UnitPrice     FORMAT 90.99        HEADING "Prix ($)"
COLUMN Quantity      FORMAT 9999         HEADING "Qte"
COLUMN Milliseconds  FORMAT 999,999,999  HEADING "Duree (ms)"
COLUMN Bytes         FORMAT 999,999,999  HEADING "Octets"

-- =============================================================================
-- 6. Formatage des Dates
-- =============================================================================
COLUMN BirthDate     FORMAT A10          HEADING "Date Naiss"
COLUMN HireDate      FORMAT A10          HEADING "Date Emb"
COLUMN InvoiceDate   FORMAT A10          HEADING "Date Fact"

-- =============================================================================
-- 7. Formatage des Alias Fréquents (Calculs, TP & Dictionnaire de Données)
-- =============================================================================
COLUMN nom_complet   FORMAT A25 TRUNCATED HEADING "Nom Complet"
COLUMN durée         FORMAT 990.99        HEADING "Duree (min)"
COLUMN duree         FORMAT 990.99        HEADING "Duree (min)"
COLUMN total_ventes  FORMAT 999,990.99    HEADING "Total Ventes ($)"
COLUMN nb_morceaux   FORMAT 9999          HEADING "Nb Morceaux"
COLUMN table_name    FORMAT A25           HEADING "Nom de la Table"
COLUMN column_name   FORMAT A25           HEADING "Nom de la Colonne"
COLUMN data_type     FORMAT A15           HEADING "Type Donnee"
COLUMN data_length   FORMAT 9999          HEADING "Taille"
COLUMN taille_ko     FORMAT 999,990.99    HEADING "Taille (Ko)"
COLUMN taille_mo     FORMAT 999,990.99    HEADING "Taille (Mo)"
COLUMN nb_lignes     FORMAT 999,999       HEADING "Nb Lignes"

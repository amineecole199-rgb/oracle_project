-- =============================================================================
-- PL/SQL AVANCE : FONCTIONS METIER, TRIGGER D'AUDIT PERSISTANT & PACKAGE
-- Projet : SGBD Oracle - Base Chinook (XEPDB1)
-- Auteur : Amine ELHAMRI
-- =============================================================================

SET SERVEROUTPUT ON;
SET LINESIZE 200 PAGESIZE 100;

-- -----------------------------------------------------------------------------
-- 1. TABLE D'AUDIT DES CHANGEMENTS DE PRIX
-- -----------------------------------------------------------------------------
BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE LOG_PRIX PURGE';
EXCEPTION
  WHEN OTHERS THEN NULL;
END;
/

CREATE TABLE LOG_PRIX (
  log_id       NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  track_id     NUMBER(10) NOT NULL,
  ancien_prix  NUMBER(10, 2),
  nouveau_prix NUMBER(10, 2),
  date_modif   DATE DEFAULT SYSDATE,
  utilisateur  VARCHAR2(50) DEFAULT USER
);

-- -----------------------------------------------------------------------------
-- 2. TRIGGER D'AUDIT PERSISTANT SUR TRACK (AFTER UPDATE OF UnitPrice)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE TRIGGER trg_audit_prix_track
AFTER UPDATE OF UnitPrice ON Track
FOR EACH ROW
WHEN (OLD.UnitPrice <> NEW.UnitPrice)
BEGIN
  INSERT INTO LOG_PRIX (track_id, ancien_prix, nouveau_prix, date_modif, utilisateur)
  VALUES (:NEW.TrackId, :OLD.UnitPrice, :NEW.UnitPrice, SYSDATE, USER);
END;
/

-- -----------------------------------------------------------------------------
-- 3. PACKAGE PKG_CHINOOK_GESTION (SPECIFICATION)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PACKAGE PKG_CHINOOK_GESTION IS
  -- Retourne le montant total depense par un client
  FUNCTION fn_total_client(p_customer_id IN Customer.CustomerId%TYPE) RETURN NUMBER;

  -- Retourne la categorie commerciale d'un client ('VIP', 'Fidele', 'Standard')
  FUNCTION fn_categorie_client(p_customer_id IN Customer.CustomerId%TYPE) RETURN VARCHAR2;

  -- Retourne la duree totale d'un album en minutes (arrondie a 2 decimales)
  FUNCTION fn_duree_album_min(p_album_id IN Album.AlbumId%TYPE) RETURN NUMBER;

  -- Retourne le chiffre d'affaires total genere dans un pays
  FUNCTION fn_ca_pays(p_pays IN Invoice.BillingCountry%TYPE) RETURN NUMBER;

  -- Augmente les prix des morceaux d'un genre donne et affiche SQL%ROWCOUNT
  PROCEDURE pr_augmenter_prix_genre(p_genre IN Genre.Name%TYPE, p_percent IN NUMBER);

  -- Affiche le Top N des clients par chiffre d'affaires
  PROCEDURE pr_top_clients(p_limite IN NUMBER DEFAULT 5);
END PKG_CHINOOK_GESTION;
/

-- -----------------------------------------------------------------------------
-- 4. PACKAGE PKG_CHINOOK_GESTION (BODY)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PACKAGE BODY PKG_CHINOOK_GESTION IS

  FUNCTION fn_total_client(p_customer_id IN Customer.CustomerId%TYPE) RETURN NUMBER IS
    v_total NUMBER := 0;
  BEGIN
    SELECT NVL(SUM(Total), 0)
    INTO v_total
    FROM Invoice
    WHERE CustomerId = p_customer_id;
    RETURN ROUND(v_total, 2);
  END fn_total_client;

  FUNCTION fn_categorie_client(p_customer_id IN Customer.CustomerId%TYPE) RETURN VARCHAR2 IS
    v_total NUMBER;
  BEGIN
    v_total := fn_total_client(p_customer_id);
    IF v_total > 40 THEN
      RETURN 'VIP';
    ELSIF v_total >= 20 THEN
      RETURN 'Fidele';
    ELSE
      RETURN 'Standard';
    END IF;
  END fn_categorie_client;

  FUNCTION fn_duree_album_min(p_album_id IN Album.AlbumId%TYPE) RETURN NUMBER IS
    v_ms NUMBER := 0;
  BEGIN
    SELECT NVL(SUM(Milliseconds), 0)
    INTO v_ms
    FROM Track
    WHERE AlbumId = p_album_id;
    RETURN ROUND(v_ms / 60000, 2);
  END fn_duree_album_min;

  FUNCTION fn_ca_pays(p_pays IN Invoice.BillingCountry%TYPE) RETURN NUMBER IS
    v_ca NUMBER := 0;
  BEGIN
    SELECT NVL(SUM(Total), 0)
    INTO v_ca
    FROM Invoice
    WHERE UPPER(BillingCountry) = UPPER(p_pays);
    RETURN ROUND(v_ca, 2);
  END fn_ca_pays;

  PROCEDURE pr_augmenter_prix_genre(p_genre IN Genre.Name%TYPE, p_percent IN NUMBER) IS
  BEGIN
    IF p_percent <= -100 THEN
      RAISE_APPLICATION_ERROR(-20010, 'Pourcentage invalide.');
    END IF;

    UPDATE Track
    SET UnitPrice = ROUND(UnitPrice * (1 + p_percent / 100), 2)
    WHERE GenreId IN (SELECT GenreId FROM Genre WHERE UPPER(Name) = UPPER(p_genre));

    DBMS_OUTPUT.PUT_LINE(SQL%ROWCOUNT || ' morceaux mis a jour pour le genre : ' || p_genre);
  END pr_augmenter_prix_genre;

  PROCEDURE pr_top_clients(p_limite IN NUMBER DEFAULT 5) IS
  BEGIN
    DBMS_OUTPUT.PUT_LINE('=== TOP ' || p_limite || ' CLIENTS ===');
    FOR r IN (
      SELECT c.CustomerId,
             c.FirstName || ' ' || c.LastName AS nom_complet,
             SUM(i.Total) AS total_depense
      FROM Customer c
      JOIN Invoice i ON c.CustomerId = i.CustomerId
      GROUP BY c.CustomerId, c.FirstName, c.LastName
      ORDER BY total_depense DESC
      FETCH FIRST p_limite ROWS ONLY
    ) LOOP
      DBMS_OUTPUT.PUT_LINE(
        RPAD(r.nom_complet, 25) || ' | ' ||
        TO_CHAR(r.total_depense, '990.99') || ' $ | ' ||
        fn_categorie_client(r.CustomerId)
      );
    END LOOP;
  END pr_top_clients;

END PKG_CHINOOK_GESTION;
/

-- -----------------------------------------------------------------------------
-- 5. TESTS DES FONCTIONS, PROCEDURES ET TRIGGER D'AUDIT
-- -----------------------------------------------------------------------------
-- Test 1 : Fonctions utilisables directement dans un SELECT
COLUMN nom_complet FORMAT A25
COLUMN categorie   FORMAT A12
SELECT CustomerId,
       FirstName || ' ' || LastName AS nom_complet,
       PKG_CHINOOK_GESTION.fn_total_client(CustomerId)     AS total_depense,
       PKG_CHINOOK_GESTION.fn_categorie_client(CustomerId) AS categorie
FROM Customer
ORDER BY total_depense DESC
FETCH FIRST 5 ROWS ONLY;

-- Test 2 : Duree des 5 premiers albums et CA par pays
COLUMN title FORMAT A35
SELECT AlbumId, Title, PKG_CHINOOK_GESTION.fn_duree_album_min(AlbumId) AS duree_min
FROM Album
ORDER BY AlbumId
FETCH FIRST 5 ROWS ONLY;

SELECT PKG_CHINOOK_GESTION.fn_ca_pays('USA')    AS ca_usa,
       PKG_CHINOOK_GESTION.fn_ca_pays('France') AS ca_france,
       PKG_CHINOOK_GESTION.fn_ca_pays('Canada') AS ca_canada
FROM DUAL;

-- Test 3 : Procedure Top Clients
EXEC PKG_CHINOOK_GESTION.pr_top_clients(5);

-- Test 4 : Augmentation temporaire + verification du trigger d'audit LOG_PRIX
SAVEPOINT avant_test_prix;
EXEC PKG_CHINOOK_GESTION.pr_augmenter_prix_genre('Blues', 10);

SELECT COUNT(*) AS nb_lignes_audit FROM LOG_PRIX;
SELECT track_id, ancien_prix, nouveau_prix, utilisateur
FROM LOG_PRIX
FETCH FIRST 5 ROWS ONLY;

ROLLBACK TO avant_test_prix;

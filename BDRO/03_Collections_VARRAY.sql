
-- ============================================================
-- FICHIER 03 : COLLECTIONS VARRAY
-- Projet : BDRO - Base de données Chinook
-- ============================================================

-- 1. CREATION DU TYPE VARRAY
-- Un client peut avoir au maximum deux numéros de contact.

CREATE TYPE telephone_list_type AS VARRAY(2)
OF VARCHAR2(40);
/

-- 2. CREATION DU TYPE OBJET CLIENT

CREATE TYPE customer_obj_type AS OBJECT (
    customer_id NUMBER(10),
    first_name  VARCHAR2(40),
    last_name   VARCHAR2(20),
    email       VARCHAR2(60),
    telephones  telephone_list_type
);
/

-- 3. CREATION DE LA TABLE OBJETS CLIENT

CREATE TABLE customer_obj_table OF customer_obj_type (
    CONSTRAINT pk_customer_obj PRIMARY KEY (customer_id)
)
OBJECT IDENTIFIER IS PRIMARY KEY;
/

-- ============================================================
-- 4. INSERTION DES CLIENTS
-- Les numéros Phone et Fax sont récupérés de Chinook.
-- Les valeurs NULL ne sont pas ajoutées dans la collection.
-- ============================================================

-- Autorise les lignes vides dans la requete (sinon SQL*Plus l'interrompt)
SET SQLBLANKLINES ON

INSERT INTO customer_obj_table
SELECT customer_obj_type(
    c.CustomerId,
    c.FirstName,
    c.LastName,
    c.Email,
    CASE
        WHEN c.Phone IS NULL AND c.Fax IS NULL
            THEN telephone_list_type()

        WHEN c.Phone IS NULL
            THEN telephone_list_type(c.Fax)

        WHEN c.Fax IS NULL
            THEN telephone_list_type(c.Phone)

        ELSE telephone_list_type(c.Phone, c.Fax)
    END
)
FROM Customer c
WHERE NOT EXISTS (
    SELECT 1
    FROM customer_obj_table co
    WHERE co.customer_id = c.CustomerId
);

COMMIT;

-- ============================================================
-- 5. CONSULTATION DES CLIENTS
-- ============================================================

SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    c.email,
    c.telephones
FROM customer_obj_table c;

-- ============================================================
-- 6. AFFICHAGE DES ELEMENTS DU VARRAY
-- TABLE() permet de parcourir la collection.
-- COLUMN_VALUE représente la valeur de chaque élément.
-- ============================================================

SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    tel.COLUMN_VALUE AS telephone
FROM customer_obj_table c,
     TABLE(c.telephones) tel;

-- ============================================================
-- 7. METHODES DES COLLECTIONS EN PL/SQL
-- ============================================================

SET SERVEROUTPUT ON;

DECLARE
    v_telephones telephone_list_type;
BEGIN
    SELECT telephones
    INTO v_telephones
    FROM customer_obj_table
    WHERE customer_id = (
        SELECT MIN(customer_id)
        FROM customer_obj_table
    );

    DBMS_OUTPUT.PUT_LINE('Nombre de telephones : '
                         || v_telephones.COUNT);

    DBMS_OUTPUT.PUT_LINE('Capacite maximale : '
                         || v_telephones.LIMIT);

    IF v_telephones.COUNT > 0 THEN
        DBMS_OUTPUT.PUT_LINE('Premier indice : '
                             || v_telephones.FIRST);

        DBMS_OUTPUT.PUT_LINE('Dernier indice : '
                             || v_telephones.LAST);
    ELSE
        DBMS_OUTPUT.PUT_LINE('La collection est vide.');
    END IF;
END;
/

-- ============================================================
-- 8. MODIFICATION D'UN VARRAY
-- Exemple : suppression du dernier élément avec TRIM.
-- On utilise une sauvegarde pour annuler cette démonstration.
-- ============================================================

SAVEPOINT avant_demo_varray;

DECLARE
    v_telephones telephone_list_type;
    v_customer_id NUMBER;
BEGIN
    SELECT customer_id, telephones
    INTO v_customer_id, v_telephones
    FROM customer_obj_table
    WHERE customer_id = (
        SELECT MIN(customer_id)
        FROM customer_obj_table
    );

    IF v_telephones.COUNT > 0 THEN
        v_telephones.TRIM;

        UPDATE customer_obj_table
        SET telephones = v_telephones
        WHERE customer_id = v_customer_id;

        DBMS_OUTPUT.PUT_LINE(
            'Nombre de numeros apres TRIM : '
            || v_telephones.COUNT
        );
    END IF;
END;
/

ROLLBACK TO avant_demo_varray;

-- ============================================================
-- 9. VERIFICATION
-- ============================================================

SELECT COUNT(*) AS nombre_clients
FROM customer_obj_table;


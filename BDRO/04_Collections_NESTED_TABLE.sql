
-- ============================================================
-- FICHIER 04 : COLLECTIONS NESTED TABLE
-- Projet : BDRO - Base de données Chinook
-- ============================================================

-- 1. TYPE OBJET REPRESENTANT UN MORCEAU
-- Un élément de la collection contient les informations
-- nécessaires pour identifier et décrire un morceau.

CREATE TYPE playlist_track_obj_type AS OBJECT (
    track_id   NUMBER(10),
    track_name VARCHAR2(200),
    unit_price NUMBER(10,2)
);
/

-- 2. TYPE COLLECTION
-- Une Nested Table est une collection de morceaux.

CREATE TYPE playlist_tracks_type AS TABLE OF
playlist_track_obj_type;
/

-- 3. TYPE OBJET PLAYLIST
-- Une playlist contient une collection de morceaux.

CREATE TYPE playlist_obj_type AS OBJECT (
    playlist_id NUMBER(10),
    name        VARCHAR2(120),
    tracks      playlist_tracks_type
);
/

-- 4. CREATION DE LA TABLE OBJETS PLAYLIST
-- STORE AS définit la table de stockage de la collection.

CREATE TABLE playlist_obj_table OF playlist_obj_type (
    CONSTRAINT pk_playlist_obj PRIMARY KEY (playlist_id)
)
OBJECT IDENTIFIER IS PRIMARY KEY
NESTED TABLE tracks STORE AS playlist_tracks_storage;
/

-- ============================================================
-- 5. INSERTION DES PLAYLISTS
-- CAST(MULTISET(...)) transforme le résultat de la sous-requête
-- en collection du type playlist_tracks_type.
-- ============================================================

INSERT INTO playlist_obj_table
SELECT playlist_obj_type(
    p.PlaylistId,
    p.Name,
    CAST(
        MULTISET(
            SELECT playlist_track_obj_type(
                t.TrackId,
                t.Name,
                t.UnitPrice
            )
            FROM PlaylistTrack pt
            JOIN Track t
                ON t.TrackId = pt.TrackId
            WHERE pt.PlaylistId = p.PlaylistId
        )
        AS playlist_tracks_type
    )
)
FROM Playlist p
WHERE NOT EXISTS (
    SELECT 1
    FROM playlist_obj_table po
    WHERE po.playlist_id = p.PlaylistId
);

COMMIT;

-- ============================================================
-- 6. CONSULTATION DES PLAYLISTS
-- ============================================================

SELECT
    p.playlist_id,
    p.name,
    p.tracks
FROM playlist_obj_table p;

-- ============================================================
-- 7. AFFICHAGE DES MORCEAUX DE CHAQUE PLAYLIST
-- TABLE() permet d'extraire les éléments de la collection.
-- ============================================================

SELECT
    p.playlist_id,
    p.name AS playlist,
    nt.track_id,
    nt.track_name,
    nt.unit_price
FROM playlist_obj_table p,
     TABLE(p.tracks) nt
ORDER BY p.playlist_id, nt.track_id;

-- ============================================================
-- 8. CONSULTATION DU NOMBRE DE MORCEAUX PAR PLAYLIST
-- ============================================================

SELECT
    p.playlist_id,
    p.name,
    (
        SELECT COUNT(*)
        FROM TABLE(p.tracks)
    ) AS nombre_morceaux
FROM playlist_obj_table p;

-- ============================================================
-- 9. INSERTION D'UN ELEMENT DANS UNE NESTED TABLE
-- Exemple à adapter : ajouter un morceau qui ne figure pas
-- encore dans la playlist numéro 1.
-- ============================================================

-- Décommenter ce bloc pour réaliser l'insertion.

-- INSERT INTO TABLE (
--     SELECT p.tracks
--     FROM playlist_obj_table p
--     WHERE p.playlist_id = 1
-- )
-- SELECT playlist_track_obj_type(
--     t.TrackId,
--     t.Name,
--     t.UnitPrice
-- )
-- FROM Track t
-- WHERE t.TrackId = (
--     SELECT MIN(t2.TrackId)
--     FROM Track t2
--     WHERE NOT EXISTS (
--         SELECT 1
--         FROM playlist_obj_table p2,
--              TABLE(p2.tracks) nt
--         WHERE p2.playlist_id = 1
--           AND nt.track_id = t2.TrackId
--     )
-- );

-- ============================================================
-- 10. MODIFICATION D'UN ELEMENT
-- Exemple : modifier le prix d'un morceau dans la playlist 1.
-- À exécuter uniquement si le morceau existe dans cette playlist.
-- ============================================================

-- UPDATE TABLE (
--     SELECT p.tracks
--     FROM playlist_obj_table p
--     WHERE p.playlist_id = 1
-- ) nt
-- SET nt.unit_price = nt.unit_price + 0.01
-- WHERE nt.track_id = 1;

-- ============================================================
-- 11. SUPPRESSION D'UN ELEMENT
-- Exemple : supprimer le morceau numéro 1 de la playlist 1.
-- ============================================================

-- DELETE FROM TABLE (
--     SELECT p.tracks
--     FROM playlist_obj_table p
--     WHERE p.playlist_id = 1
-- ) nt
-- WHERE nt.track_id = 1;

-- ============================================================
-- 12. METHODES DES COLLECTIONS EN PL/SQL
-- COUNT, FIRST, LAST, EXISTS et DELETE.
-- Les suppressions ci-dessous ne concernent que la copie locale.
-- ============================================================

SET SERVEROUTPUT ON;

DECLARE
    v_tracks playlist_tracks_type;
    v_first  PLS_INTEGER;
    v_last   PLS_INTEGER;
BEGIN
    SELECT tracks
    INTO v_tracks
    FROM playlist_obj_table
    WHERE playlist_id = (
        SELECT MIN(playlist_id)
        FROM playlist_obj_table
    );

    DBMS_OUTPUT.PUT_LINE('Nombre de morceaux : '
                         || v_tracks.COUNT);

    IF v_tracks.COUNT > 0 THEN
        v_first := v_tracks.FIRST;
        v_last := v_tracks.LAST;

        DBMS_OUTPUT.PUT_LINE('Premier indice : ' || v_first);
        DBMS_OUTPUT.PUT_LINE('Dernier indice : ' || v_last);

        IF v_tracks.EXISTS(v_first) THEN
            DBMS_OUTPUT.PUT_LINE(
                'Le premier element existe.'
            );

            v_tracks.DELETE(v_first);

            DBMS_OUTPUT.PUT_LINE(
                'Nombre apres DELETE local : '
                || v_tracks.COUNT
            );
        END IF;
    ELSE
        DBMS_OUTPUT.PUT_LINE('La collection est vide.');
    END IF;
END;
/

-- ============================================================
-- 13. UTILISATION DE TRIM
-- TRIM supprime le dernier élément de la collection locale.
-- Cette opération ne modifie pas la table objets.
-- ============================================================

DECLARE
    v_tracks playlist_tracks_type;
BEGIN
    SELECT tracks
    INTO v_tracks
    FROM playlist_obj_table
    WHERE playlist_id = (
        SELECT MIN(playlist_id)
        FROM playlist_obj_table
    );

    IF v_tracks.COUNT > 0 THEN
        v_tracks.TRIM;

        DBMS_OUTPUT.PUT_LINE(
            'Nombre apres TRIM local : '
            || v_tracks.COUNT
        );
    END IF;
END;
/

-- ============================================================
-- 14. VERIFICATION
-- ============================================================

SELECT COUNT(*) AS nombre_playlists
FROM playlist_obj_table;

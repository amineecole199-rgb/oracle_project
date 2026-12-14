
-- ============================================================
-- FICHIER 02 : MANIPULATION DES OBJETS
-- Projet : BDRO - Base de données Chinook
-- ============================================================

-- 1. INSERTION DES ARTISTES
-- Transfert des données de la table relationnelle ARTIST.

INSERT INTO artiste_obj_table
SELECT artiste_obj_type(a.ArtistId, a.Name)
FROM Artist a
WHERE NOT EXISTS (
    SELECT 1
    FROM artiste_obj_table ao
    WHERE ao.artist_id = a.ArtistId
);

-- 2. INSERTION DES GENRES

INSERT INTO genre_obj_table
SELECT genre_obj_type(g.GenreId, g.Name)
FROM Genre g
WHERE NOT EXISTS (
    SELECT 1
    FROM genre_obj_table go
    WHERE go.genre_id = g.GenreId
);

-- 3. INSERTION DES ALBUMS
-- REF permet de créer une référence vers l'artiste correspondant.

INSERT INTO album_obj_table
SELECT album_obj_type(
    a.AlbumId,
    a.Title,
    (
        SELECT REF(ar)
        FROM artiste_obj_table ar
        WHERE ar.artist_id = a.ArtistId
    )
)
FROM Album a
WHERE NOT EXISTS (
    SELECT 1
    FROM album_obj_table ao
    WHERE ao.album_id = a.AlbumId
);

-- 4. INSERTION DES MORCEAUX
-- Chaque morceau référence son album et son genre.

INSERT INTO track_obj_table
SELECT track_obj_type(
    t.TrackId,
    t.Name,
    t.Composer,
    t.Milliseconds,
    t.UnitPrice,
    (
        SELECT REF(al)
        FROM album_obj_table al
        WHERE al.album_id = t.AlbumId
    ),
    (
        SELECT REF(g)
        FROM genre_obj_table g
        WHERE g.genre_id = t.GenreId
    )
)
FROM Track t
WHERE NOT EXISTS (
    SELECT 1
    FROM track_obj_table tobj
    WHERE tobj.track_id = t.TrackId
);

COMMIT;

-- ============================================================
-- 5. CONSULTATION DES OBJETS
-- ============================================================

-- Afficher les artistes.

SELECT VALUE(a)
FROM artiste_obj_table a;

-- Afficher les albums.

SELECT VALUE(a)
FROM album_obj_table a;

-- Afficher les morceaux.

SELECT VALUE(t)
FROM track_obj_table t;

-- ============================================================
-- 6. UTILISATION DE REF
-- ============================================================

-- Obtenir la référence d'un artiste.

SELECT REF(a)
FROM artiste_obj_table a
WHERE a.artist_id = 1;

-- ============================================================
-- 7. UTILISATION DE DEREF
-- ============================================================

-- Afficher les albums avec le nom de leur artiste.

SELECT
    a.album_id,
    a.title,
    DEREF(a.artist_ref).name AS artiste
FROM album_obj_table a;

-- Afficher les morceaux avec leur album et leur genre.

SELECT
    t.track_id,
    t.name AS morceau,
    DEREF(t.album_ref).title AS album,
    DEREF(t.genre_ref).name AS genre
FROM track_obj_table t;

-- ============================================================
-- 8. MODIFICATION D'UN OBJET
-- ============================================================

-- Exemple : augmenter temporairement le prix d'un morceau.
-- La modification sera annulée après vérification.

SAVEPOINT avant_modification;

UPDATE track_obj_table
SET unit_price = unit_price + 0.01
WHERE track_id = (
    SELECT MIN(track_id)
    FROM track_obj_table
);

SELECT track_id, name, unit_price
FROM track_obj_table
WHERE track_id = (
    SELECT MIN(track_id)
    FROM track_obj_table
);

ROLLBACK TO avant_modification;

-- ============================================================
-- 9. SUPPRESSION D'UN OBJET
-- ============================================================

-- Exemple pédagogique de suppression temporaire.

SAVEPOINT avant_suppression;

DELETE FROM track_obj_table
WHERE track_id = (
    SELECT MAX(track_id)
    FROM track_obj_table
);

ROLLBACK TO avant_suppression;

-- ============================================================
-- 10. VERIFICATION DES EFFECTIFS
-- ============================================================

SELECT COUNT(*) AS nombre_artistes
FROM artiste_obj_table;

SELECT COUNT(*) AS nombre_genres
FROM genre_obj_table;

SELECT COUNT(*) AS nombre_albums
FROM album_obj_table;

SELECT COUNT(*) AS nombre_morceaux
FROM track_obj_table;

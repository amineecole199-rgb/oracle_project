
-- ============================================================
-- FICHIER 01 : TYPES ET TABLES OBJETS
-- Projet : BDRO - Base de données Chinook
-- Oracle Database 21c
-- ============================================================

-- 1. TYPE OBJET ARTISTE
-- Un artiste est identifié par son ID et son nom.

CREATE TYPE artiste_obj_type AS OBJECT (
    artist_id NUMBER(10),
    name      VARCHAR2(120)
);
/

-- 2. TYPE OBJET GENRE
-- Un genre décrit la catégorie musicale d'un morceau.

CREATE TYPE genre_obj_type AS OBJECT (
    genre_id NUMBER(10),
    name     VARCHAR2(120)
);
/

-- 3. TYPE OBJET ALBUM
-- Chaque album possède une référence vers son artiste.

CREATE TYPE album_obj_type AS OBJECT (
    album_id   NUMBER(10),
    title      VARCHAR2(160),
    artist_ref REF artiste_obj_type
);
/

-- 4. TYPE OBJET TRACK
-- Chaque morceau référence son album et son genre.

CREATE TYPE track_obj_type AS OBJECT (
    track_id    NUMBER(10),
    name        VARCHAR2(200),
    composer    VARCHAR2(220),
    milliseconds NUMBER(10),
    unit_price  NUMBER(10,2),
    album_ref   REF album_obj_type,
    genre_ref   REF genre_obj_type
);
/

-- ============================================================
-- 5. CREATION DES TABLES OBJETS
-- ============================================================

-- Table objets des artistes

CREATE TABLE artiste_obj_table OF artiste_obj_type (
    CONSTRAINT pk_artiste_obj PRIMARY KEY (artist_id)
)
OBJECT IDENTIFIER IS PRIMARY KEY;
/

-- Table objets des genres

CREATE TABLE genre_obj_table OF genre_obj_type (
    CONSTRAINT pk_genre_obj PRIMARY KEY (genre_id)
)
OBJECT IDENTIFIER IS PRIMARY KEY;
/

-- Table objets des albums
-- SCOPE limite artist_ref aux objets de artiste_obj_table.

CREATE TABLE album_obj_table OF album_obj_type (
    CONSTRAINT pk_album_obj PRIMARY KEY (album_id),
    SCOPE FOR (artist_ref) IS artiste_obj_table
)
OBJECT IDENTIFIER IS PRIMARY KEY;
/

-- Table objets des morceaux
-- Chaque REF est associé à sa table objets correspondante.

CREATE TABLE track_obj_table OF track_obj_type (
    CONSTRAINT pk_track_obj PRIMARY KEY (track_id),
    SCOPE FOR (album_ref) IS album_obj_table,
    SCOPE FOR (genre_ref) IS genre_obj_table
)
OBJECT IDENTIFIER IS PRIMARY KEY;
/

-- ============================================================
-- 6. VERIFICATION DES TABLES OBJETS
-- ============================================================

DESC artiste_obj_table;
DESC genre_obj_table;
DESC album_obj_table;
DESC track_obj_table;

-- Vérification des tables créées dans le schéma.

SELECT table_name
FROM user_tables
WHERE table_name IN (
    'ARTISTE_OBJ_TABLE',
    'GENRE_OBJ_TABLE',
    'ALBUM_OBJ_TABLE',
    'TRACK_OBJ_TABLE'
)
ORDER BY table_name;

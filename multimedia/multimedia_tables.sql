-- ============================================================================
-- 02_TABLES_MULTIMEDIA.SQL : CRÉATION DES 6 TABLES SPÉCIALISÉES (DDL)
-- Connexion : CHINOOK (XEPDB1)
-- ============================================================================

-- 1. ALBUM_MEDIA (Relation 1-N : pochettes BLOB, livrets PDF, visuels)
CREATE TABLE Album_Media (
    MediaId       NUMBER GENERATED ALWAYS AS IDENTITY,
    AlbumId       NUMBER        NOT NULL,
    Nom_Fichier   VARCHAR2(255) NOT NULL,
    Type_Mime     VARCHAR2(100) NOT NULL,
    Categorie     VARCHAR2(20)  NOT NULL,
    Contenu_Blob  BLOB,
    Fichier_Bfile BFILE,
    Date_Ajout    TIMESTAMP DEFAULT SYSTIMESTAMP,
    CONSTRAINT pk_album_media       PRIMARY KEY (MediaId),
    CONSTRAINT fk_album_media_album FOREIGN KEY (AlbumId) REFERENCES Album(AlbumId),
    CONSTRAINT ck_album_media_cat   CHECK (Categorie IN ('POCHETTE', 'LIVRET_PDF', 'VISUEL_PROMO'))
);

-- 2. TRACK_MEDIA (Relation 1-N : extraits audio BFILE, partitions PDF BLOB)
CREATE TABLE Track_Media (
    MediaId       NUMBER GENERATED ALWAYS AS IDENTITY,
    TrackId       NUMBER        NOT NULL,
    Nom_Fichier   VARCHAR2(255) NOT NULL,
    Type_Mime     VARCHAR2(100) NOT NULL,
    Categorie     VARCHAR2(20)  NOT NULL,
    Contenu_Blob  BLOB,
    Fichier_Bfile BFILE,
    Date_Ajout    TIMESTAMP DEFAULT SYSTIMESTAMP,
    CONSTRAINT pk_track_media       PRIMARY KEY (MediaId),
    CONSTRAINT fk_track_media_track FOREIGN KEY (TrackId) REFERENCES Track(TrackId),
    CONSTRAINT ck_track_media_cat   CHECK (Categorie IN ('EXTRAIT_AUDIO', 'PARTITION_PDF', 'CLIP_VIDEO'))
);

-- 3. ARTIST_MEDIA (Relation 1-N : photos promo BLOB, contrats PDF, interviews BFILE)
CREATE TABLE Artist_Media (
    MediaId       NUMBER GENERATED ALWAYS AS IDENTITY,
    ArtistId      NUMBER        NOT NULL,
    Nom_Fichier   VARCHAR2(255) NOT NULL,
    Type_Mime     VARCHAR2(100) NOT NULL,
    Categorie     VARCHAR2(20)  NOT NULL,
    Contenu_Blob  BLOB,
    Fichier_Bfile BFILE,
    Date_Ajout    TIMESTAMP DEFAULT SYSTIMESTAMP,
    CONSTRAINT pk_artist_media      PRIMARY KEY (MediaId),
    CONSTRAINT fk_artist_media_art  FOREIGN KEY (ArtistId) REFERENCES Artist(ArtistId),
    CONSTRAINT ck_artist_media_cat  CHECK (Categorie IN ('PHOTO', 'CONTRAT_PDF', 'INTERVIEW_VIDEO'))
);

-- 4. TRACK_LYRICS (Relation 1-1 : paroles CLOB > 4000 octets + JSON)
CREATE TABLE Track_Lyrics (
    TrackId          NUMBER       NOT NULL,
    Langue           VARCHAR2(10) DEFAULT 'EN' NOT NULL,
    Paroles          CLOB         NOT NULL,
    Metadonnees_Json CLOB,
    Date_Maj         TIMESTAMP    DEFAULT SYSTIMESTAMP,
    CONSTRAINT pk_track_lyrics       PRIMARY KEY (TrackId),
    CONSTRAINT fk_track_lyrics_track FOREIGN KEY (TrackId) REFERENCES Track(TrackId),
    CONSTRAINT ck_track_lyrics_json  CHECK (Metadonnees_Json IS JSON)
);

-- 5. INVOICE_DOCUMENT (Relation 1-1 : archivage légal des factures PDF en BLOB)
CREATE TABLE Invoice_Document (
    DocId           NUMBER GENERATED ALWAYS AS IDENTITY,
    InvoiceId       NUMBER        NOT NULL,
    Nom_Pdf         VARCHAR2(255) NOT NULL,
    Contenu_Pdf     BLOB          NOT NULL,
    Signature_Hex   VARCHAR2(16),
    Date_Archivage  TIMESTAMP     DEFAULT SYSTIMESTAMP,
    CONSTRAINT pk_invoice_doc        PRIMARY KEY (DocId),
    CONSTRAINT uk_invoice_doc_inv    UNIQUE (InvoiceId),
    CONSTRAINT fk_invoice_doc_inv    FOREIGN KEY (InvoiceId) REFERENCES Invoice(InvoiceId)
);

-- 6. EMPLOYEE_BADGE (Relation 1-1 : photos d'identité RH en BLOB)
CREATE TABLE Employee_Badge (
    BadgeId          NUMBER GENERATED ALWAYS AS IDENTITY,
    EmployeeId       NUMBER        NOT NULL,
    Photo_Profil     BLOB,
    Type_Mime        VARCHAR2(50)  DEFAULT 'image/jpeg',
    Date_Expiration  DATE          NOT NULL,
    CONSTRAINT pk_employee_badge     PRIMARY KEY (BadgeId),
    CONSTRAINT uk_employee_badge_emp UNIQUE (EmployeeId),
    CONSTRAINT fk_employee_badge_emp FOREIGN KEY (EmployeeId) REFERENCES Employee(EmployeeId)
);

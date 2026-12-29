--
-- Tracks Database Schema
-- Following naming conventions from db.sql
--
PRAGMA foreign_keys = off;
BEGIN TRANSACTION;

-- Table: TrackTypes
CREATE TABLE IF NOT EXISTS TrackTypes (
    Id   INTEGER UNIQUE
                 PRIMARY KEY AUTOINCREMENT
                 NOT NULL,
    Name TEXT    UNIQUE
                 NOT NULL
);


-- Table: Tracks
CREATE TABLE IF NOT EXISTS Tracks (
    Id          INTEGER UNIQUE
                        PRIMARY KEY AUTOINCREMENT
                        NOT NULL,
    GameId      INTEGER REFERENCES Games (Id) 
                        NOT NULL,
    TypeId      INTEGER REFERENCES TrackTypes (Id),
    ParentId    INTEGER REFERENCES Tracks (Id),
    Name        TEXT    NOT NULL,
    Path        TEXT    NOT NULL,
    SubPath     TEXT,
    Country     TEXT,
    City        TEXT,
    Distance    REAL,
    Length      NUMERIC,
    Width       INTEGER,
    PitBoxes    INTEGER,
    Run         TEXT,
    Year        INTEGER,
    Latitude    TEXT,
    Longitude   TEXT,
    IsNew       INTEGER NOT NULL
                        DEFAULT (1),
    Status      INTEGER NOT NULL
                        DEFAULT (1),
    Rating      INTEGER,
    Author      TEXT,
    Version     TEXT    NOT NULL
                        DEFAULT (0),
    Notes       TEXT,
    Details     TEXT
);


-- Table: Tracks_Tags
CREATE TABLE IF NOT EXISTS Tracks_Tags (
    TrackId INTEGER REFERENCES Tracks (Id),
    TagId   INTEGER
);


-- Table: TrackTags
CREATE TABLE IF NOT EXISTS TrackTags (
    Id  INTEGER PRIMARY KEY AUTOINCREMENT
                UNIQUE
                NOT NULL,
    Tag TEXT    UNIQUE
                NOT NULL
);


COMMIT TRANSACTION;
PRAGMA foreign_keys = on;

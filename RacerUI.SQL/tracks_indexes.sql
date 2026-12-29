--
-- File generated with SQLiteStudio v3.4.17 on Fri Jan 30 22:57:22 2026
--
-- Text encoding used: System
--
PRAGMA foreign_keys = off;
BEGIN TRANSACTION;

-- Table: Tracks
CREATE TABLE IF NOT EXISTS Tracks (
    Id        INTEGER UNIQUE
                      PRIMARY KEY AUTOINCREMENT
                      NOT NULL,
    GameId    INTEGER REFERENCES Games (Id) 
                      NOT NULL,
    TypeId    INTEGER REFERENCES TrackTypes (Id),
    Name      TEXT    NOT NULL,
    Path      TEXT    NOT NULL,
    Country   TEXT,
    City      TEXT,
    Distance  REAL,
    Length    INTEGER,
    Width     INTEGER,
    PitBoxes  INTEGER,
    Run       TEXT,
    Year      INTEGER,
    Latitude  TEXT,
    Longitude TEXT,
    IsNew     INTEGER NOT NULL
                      DEFAULT (1),
    Status    INTEGER NOT NULL
                      DEFAULT (1),
    Rating    INTEGER,
    Author    TEXT,
    Version   TEXT    NOT NULL
                      DEFAULT (0),
    Notes     TEXT,
    Details   TEXT
);


-- Index: Tracks_Types
CREATE INDEX IF NOT EXISTS Tracks_Types ON Tracks (
    GameId,
    TypeId
);


-- Index: TracksPaths
CREATE INDEX IF NOT EXISTS TracksPaths ON Tracks (
    GameId,
    Path
);


-- Index: Tracks_Country
CREATE INDEX IF NOT EXISTS Tracks_Country ON Tracks (
    GameId,
    Country
);


-- Index: Tracks_Years
CREATE INDEX IF NOT EXISTS Tracks_Years ON Tracks (
    GameId,
    Year
);


-- Index: Tracks_Rating
CREATE INDEX IF NOT EXISTS Tracks_Rating ON Tracks (
    GameId,
    Rating
);


-- Index: Tracks_Length
CREATE INDEX IF NOT EXISTS Tracks_Length ON Tracks (
    GameId,
    Length
);


-- Sort-covering indexes (ParentId IS NULL filter + ORDER BY x, Name)
-- Index: Tracks_Sort_Name
CREATE INDEX IF NOT EXISTS Tracks_Sort_Name ON Tracks (
    ParentId,
    Name
);


-- Index: Tracks_Sort_Year
CREATE INDEX IF NOT EXISTS Tracks_Sort_Year ON Tracks (
    ParentId,
    Year DESC,
    Name
);


-- Index: Tracks_Sort_Rating
CREATE INDEX IF NOT EXISTS Tracks_Sort_Rating ON Tracks (
    ParentId,
    Rating DESC,
    Name
);


-- Index: Tracks_Sort_Length
CREATE INDEX IF NOT EXISTS Tracks_Sort_Length ON Tracks (
    ParentId,
    Length DESC,
    Name
);


COMMIT TRANSACTION;
PRAGMA foreign_keys = on;

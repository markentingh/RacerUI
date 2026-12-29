--
-- Favorites Database Schema
-- Following naming conventions from db.sql / tracks.sql
--
PRAGMA foreign_keys = off;
BEGIN TRANSACTION;

-- Table: Favorites
-- ConfigJson stores only the race settings snapshot (time of day, weather
-- system, wind, track state). Car/skin/track are linked by FK; TrackId is the
-- effective track row, i.e. a layout row when a layout was selected.
CREATE TABLE IF NOT EXISTS Favorites (
    Id         INTEGER UNIQUE
                       PRIMARY KEY AUTOINCREMENT
                       NOT NULL,
    Title      TEXT    NOT NULL,
    ConfigJson TEXT    NOT NULL,
    CarId      INTEGER REFERENCES Cars (Id),
    CarSkinId  INTEGER REFERENCES Cars_Skins (Id),
    TrackId    INTEGER REFERENCES Tracks (Id),
    Created    TEXT
);

COMMIT;

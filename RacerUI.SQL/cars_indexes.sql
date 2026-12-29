--
-- Cars Indexes
-- Following naming conventions from tracks_indexes.sql
--
PRAGMA foreign_keys = off;
BEGIN TRANSACTION;

-- Index: Cars_Path
CREATE INDEX IF NOT EXISTS Cars_Path ON Cars (
    GameId,
    Path
);


-- Index: Cars_Name
CREATE INDEX IF NOT EXISTS Cars_Name ON Cars (
    GameId,
    Name
);


-- Index: Cars_Country
CREATE INDEX IF NOT EXISTS Cars_Country ON Cars (
    GameId,
    Country
);


-- Index: Cars_MakeId
CREATE INDEX IF NOT EXISTS Cars_MakeId ON Cars (
    GameId,
    MakeId
);


-- Index: Cars_ModelId
CREATE INDEX IF NOT EXISTS Cars_ModelId ON Cars (
    GameId,
    ModelId
);


-- Index: Cars_Year
CREATE INDEX IF NOT EXISTS Cars_Year ON Cars (
    GameId,
    Year
);


-- Index: Cars_Rating
CREATE INDEX IF NOT EXISTS Cars_Rating ON Cars (
    GameId,
    Rating
);


-- Index: Cars_MaxSpeed
CREATE INDEX IF NOT EXISTS Cars_MaxSpeed ON Cars (
    GameId,
    MaxSpeed
);


-- Sort-covering indexes (serve ORDER BY x, Name directly)
-- Index: Cars_Sort_Name
CREATE INDEX IF NOT EXISTS Cars_Sort_Name ON Cars (
    Name
);


-- Index: Cars_Sort_Year
CREATE INDEX IF NOT EXISTS Cars_Sort_Year ON Cars (
    Year DESC,
    Name
);


-- Index: Cars_Sort_Rating
CREATE INDEX IF NOT EXISTS Cars_Sort_Rating ON Cars (
    Rating DESC,
    Name
);


-- Index: Cars_Sort_MaxSpeed
CREATE INDEX IF NOT EXISTS Cars_Sort_MaxSpeed ON Cars (
    MaxSpeed DESC,
    Name
);


COMMIT TRANSACTION;
PRAGMA foreign_keys = on;

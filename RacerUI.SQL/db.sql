--
-- File generated with SQLiteStudio v3.4.17 on Fri Jan 30 12:27:00 2026
--
-- Text encoding used: System
--
PRAGMA foreign_keys = off;
BEGIN TRANSACTION;

-- Table: CarMakes
CREATE TABLE IF NOT EXISTS CarMakes (
    Id          INTEGER PRIMARY KEY AUTOINCREMENT
                        UNIQUE
                        NOT NULL,
    Name        TEXT    UNIQUE
                        NOT NULL,
    Logo        TEXT,
    CountryCode TEXT
);


-- Table: CarModels
CREATE TABLE IF NOT EXISTS CarModels (
    Id     INTEGER PRIMARY KEY AUTOINCREMENT
                   UNIQUE
                   NOT NULL,
    MakeId INTEGER REFERENCES CarMakes (Id),
    Name   TEXT    UNIQUE
                   NOT NULL
);


-- Table: Cars
CREATE TABLE IF NOT EXISTS Cars (
    Id               INTEGER UNIQUE
                             PRIMARY KEY AUTOINCREMENT,
    ParentId         INTEGER,
    GameId           INTEGER REFERENCES Games (Id) 
                             NOT NULL,
    MakeId           INTEGER REFERENCES CarMakes (Id),
    ModelId          INTEGER REFERENCES CarModels (Id),
    TeamId           INTEGER,
    IsNew            INTEGER NOT NULL
                             DEFAULT (1),
    Year             INTEGER,
    Name             TEXT,
    Path             TEXT    NOT NULL,
    Country          TEXT,
    ShortDescription TEXT,
    Author           TEXT,
    Class            TEXT,
    MinBHP           REAL,
    MaxBHP           REAL,
    MinTorque        REAL,
    MaxTorque        REAL,
    Weight           REAL,
    MaxSpeed         REAL,
    ZeroTo100kmph    REAL,
    ZeroTo60mph      REAL,
    PWRatioKgPerHp   REAL,
    Status           INTEGER NOT NULL
                             DEFAULT (1),
    Rating           INTEGER,
    Gears            INTEGER DEFAULT (5),
    Shifter          INTEGER DEFAULT (0),
    AutoClutch       INTEGER DEFAULT (0),
    MaxRPM           INTEGER,
    LimitRPM         INTEGER,
    MaxFuel          INTEGER,
    KPL              REAL,
    PowerCurve       TEXT,
    TorqueCurve      TEXT,
    Notes            TEXT,
    Details          TEXT,
    Credits          TEXT,
    DriveType        TEXT,
    Engine           TEXT,
    Brakes           TEXT,
    Suspension       TEXT,
    Tires            TEXT,
    Seats            INTEGER,
    DriverSide       INTEGER DEFAULT ( -1),
    Turbo            TEXT,
    Nitrous          TEXT,
    Modkit           TEXT,
    Version          TEXT    NOT NULL
                             DEFAULT (0) 
);


-- Table: Cars_Drivers
CREATE TABLE IF NOT EXISTS Cars_Drivers (
    CarId    INTEGER REFERENCES Cars (Id) 
                     NOT NULL,
    DriverId INTEGER REFERENCES Drivers (Id) 
                     NOT NULL,
    SkinId   INTEGER REFERENCES Cars_Skins (Id) 
                     NOT NULL
);


-- Table: Cars_Skins
CREATE TABLE IF NOT EXISTS Cars_Skins (
    Id       INTEGER PRIMARY KEY AUTOINCREMENT
                     UNIQUE
                     NOT NULL,
    CarId    INTEGER REFERENCES Cars (Id),
    Name     TEXT    NOT NULL,
    Path     TEXT    NOT NULL,
    Number   TEXT,
    Favorite INTEGER
);


-- Table: Cars_Specializations
CREATE TABLE IF NOT EXISTS Cars_Specializations (
    CarId            INTEGER REFERENCES Cars (Id) 
                             NOT NULL,
    SpecializationId INTEGER REFERENCES RacingSpecializations (Id) 
                             NOT NULL
);


-- Table: Cars_Styling
CREATE TABLE IF NOT EXISTS Cars_Styling (
    CarId     INTEGER REFERENCES Cars (Id) 
                      NOT NULL,
    StylingId INTEGER REFERENCES CarStyling (Id) 
                      NOT NULL
);


-- Table: Cars_Tags
CREATE TABLE IF NOT EXISTS Cars_Tags (
    CarId INTEGER REFERENCES Cars (Id),
    TagId INTEGER
);


-- Table: Cars_Types
CREATE TABLE IF NOT EXISTS Cars_Types (
    CarId  INTEGER REFERENCES Cars (Id) 
                   NOT NULL,
    TypeId INTEGER REFERENCES CarTypes (Id) 
                   NOT NULL
);


-- Table: CarStyling
CREATE TABLE IF NOT EXISTS CarStyling (
    Id   INTEGER PRIMARY KEY AUTOINCREMENT
                 UNIQUE
                 NOT NULL,
    Name TEXT    UNIQUE
                 NOT NULL
);


-- Table: CarTags
CREATE TABLE IF NOT EXISTS CarTags (
    Id  INTEGER PRIMARY KEY AUTOINCREMENT
                UNIQUE
                NOT NULL,
    Tag TEXT    UNIQUE
                NOT NULL
);


-- Table: CarTypes
CREATE TABLE IF NOT EXISTS CarTypes (
    Id   INTEGER UNIQUE
                 PRIMARY KEY AUTOINCREMENT
                 NOT NULL,
    Name TEXT    UNIQUE
);


-- Table: Countries
CREATE TABLE IF NOT EXISTS Countries (
    Name TEXT PRIMARY KEY
              NOT NULL
              UNIQUE,
    Code TEXT
);


-- Table: Drivers
CREATE TABLE IF NOT EXISTS Drivers (
    Id   INTEGER PRIMARY KEY AUTOINCREMENT
                 NOT NULL
                 UNIQUE,
    Name TEXT    NOT NULL
);


-- Table: Games
CREATE TABLE IF NOT EXISTS Games (
    Id   INTEGER PRIMARY KEY AUTOINCREMENT
                 NOT NULL
                 UNIQUE,
    Name TEXT    UNIQUE
                 NOT NULL,
    Path TEXT    NOT NULL
                 UNIQUE
);


-- Table: RacingSpecializations
CREATE TABLE IF NOT EXISTS RacingSpecializations (
    Id    INTEGER PRIMARY KEY AUTOINCREMENT
                  UNIQUE
                  NOT NULL,
    Name  TEXT    UNIQUE
                  NOT NULL,
    Label TEXT
);


-- Table: Teams
CREATE TABLE IF NOT EXISTS Teams (
    Id      INTEGER PRIMARY KEY AUTOINCREMENT
                    UNIQUE
                    NOT NULL,
    Name    TEXT    UNIQUE
                    NOT NULL,
    Website TEXT,
    Logo    TEXT
);


COMMIT TRANSACTION;
PRAGMA foreign_keys = on;

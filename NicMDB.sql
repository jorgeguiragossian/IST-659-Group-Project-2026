/* =========================================================
   nicmdb-up-down.sql
   Purpose: Internal model + initial state data (repeatable)
   Pattern: UP/DOWN/VERIFY with soft creates/drops + GO batches
   ========================================================= */

------------------------------------------------------------
-- UP: Create DB + switch context
------------------------------------------------------------
IF DB_ID('NicMDB') IS NULL
    CREATE DATABASE NicMDB;
GO

USE NicMDB;
GO

------------------------------------------------------------
-- DOWN: Remove objects (LIFO order: constraints -> tables)
------------------------------------------------------------

-- Drop FKs (soft)
IF EXISTS (
    SELECT 1
    FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
    WHERE CONSTRAINT_TYPE = 'FOREIGN KEY'
      AND CONSTRAINT_NAME = 'fk_FilmCredit_Film'
)
    ALTER TABLE dbo.FilmCredit DROP CONSTRAINT fk_FilmCredit_Film;
GO

IF EXISTS (
    SELECT 1
    FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
    WHERE CONSTRAINT_TYPE = 'FOREIGN KEY'
      AND CONSTRAINT_NAME = 'fk_FilmCredit_Person'
)
    ALTER TABLE dbo.FilmCredit DROP CONSTRAINT fk_FilmCredit_Person;
GO

IF EXISTS (
    SELECT 1
    FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
    WHERE CONSTRAINT_TYPE = 'FOREIGN KEY'
      AND CONSTRAINT_NAME = 'fk_FilmCredit_RoleType'
)
    ALTER TABLE dbo.FilmCredit DROP CONSTRAINT fk_FilmCredit_RoleType;
GO

IF EXISTS (
    SELECT 1
    FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
    WHERE CONSTRAINT_TYPE = 'FOREIGN KEY'
      AND CONSTRAINT_NAME = 'fk_FilmCredit_ActingRoleClass'
)
    ALTER TABLE dbo.FilmCredit DROP CONSTRAINT fk_FilmCredit_ActingRoleClass;
GO

IF EXISTS (
    SELECT 1
    FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
    WHERE CONSTRAINT_TYPE = 'FOREIGN KEY'
      AND CONSTRAINT_NAME = 'fk_RageMoment_Film'
)
    ALTER TABLE dbo.RageMoment DROP CONSTRAINT fk_RageMoment_Film;
GO

IF EXISTS (
    SELECT 1
    FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
    WHERE CONSTRAINT_TYPE = 'FOREIGN KEY'
      AND CONSTRAINT_NAME = 'fk_FilmGenre_Film'
)
    ALTER TABLE dbo.FilmGenre DROP CONSTRAINT fk_FilmGenre_Film;
GO

IF EXISTS (
    SELECT 1
    FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
    WHERE CONSTRAINT_TYPE = 'FOREIGN KEY'
      AND CONSTRAINT_NAME = 'fk_FilmGenre_Genre'
)
    ALTER TABLE dbo.FilmGenre DROP CONSTRAINT fk_FilmGenre_Genre;
GO

IF EXISTS (
    SELECT 1
    FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
    WHERE CONSTRAINT_TYPE = 'FOREIGN KEY'
      AND CONSTRAINT_NAME = 'fk_FPC_Film'
)
    ALTER TABLE dbo.FilmProductionCompany DROP CONSTRAINT fk_FPC_Film;
GO

IF EXISTS (
    SELECT 1
    FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
    WHERE CONSTRAINT_TYPE = 'FOREIGN KEY'
      AND CONSTRAINT_NAME = 'fk_FPC_ProductionCompany'
)
    ALTER TABLE dbo.FilmProductionCompany DROP CONSTRAINT fk_FPC_ProductionCompany;
GO

IF EXISTS (
    SELECT 1
    FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
    WHERE CONSTRAINT_TYPE = 'FOREIGN KEY'
      AND CONSTRAINT_NAME = 'fk_FilmRating_Film'
)
    ALTER TABLE dbo.FilmRating DROP CONSTRAINT fk_FilmRating_Film;
GO

IF EXISTS (
    SELECT 1
    FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
    WHERE CONSTRAINT_TYPE = 'FOREIGN KEY'
      AND CONSTRAINT_NAME = 'fk_FilmRating_RatingSource'
)
    ALTER TABLE dbo.FilmRating DROP CONSTRAINT fk_FilmRating_RatingSource;
GO

IF EXISTS (
    SELECT 1
    FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
    WHERE CONSTRAINT_TYPE = 'FOREIGN KEY'
      AND CONSTRAINT_NAME = 'fk_FilmFinancials_Film'
)
    ALTER TABLE dbo.FilmFinancials DROP CONSTRAINT fk_FilmFinancials_Film;
GO

IF EXISTS (
    SELECT 1
    FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
    WHERE CONSTRAINT_TYPE = 'FOREIGN KEY'
      AND CONSTRAINT_NAME = 'fk_FilmAward_Film'
)
    ALTER TABLE dbo.FilmAward DROP CONSTRAINT fk_FilmAward_Film;
GO

IF EXISTS (
    SELECT 1
    FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
    WHERE CONSTRAINT_TYPE = 'FOREIGN KEY'
      AND CONSTRAINT_NAME = 'fk_FilmAward_AwardType'
)
    ALTER TABLE dbo.FilmAward DROP CONSTRAINT fk_FilmAward_AwardType;
GO

IF EXISTS (
    SELECT 1
    FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
    WHERE CONSTRAINT_TYPE = 'FOREIGN KEY'
      AND CONSTRAINT_NAME = 'fk_FilmAward_AwardResult'
)
    ALTER TABLE dbo.FilmAward DROP CONSTRAINT fk_FilmAward_AwardResult;
GO

-- Drop tables (child -> parent)
IF OBJECT_ID('dbo.FilmAward', 'U') IS NOT NULL DROP TABLE dbo.FilmAward;
GO
IF OBJECT_ID('dbo.FilmFinancials', 'U') IS NOT NULL DROP TABLE dbo.FilmFinancials;
GO
IF OBJECT_ID('dbo.FilmRating', 'U') IS NOT NULL DROP TABLE dbo.FilmRating;
GO
IF OBJECT_ID('dbo.FilmProductionCompany', 'U') IS NOT NULL DROP TABLE dbo.FilmProductionCompany;
GO
IF OBJECT_ID('dbo.FilmGenre', 'U') IS NOT NULL DROP TABLE dbo.FilmGenre;
GO
IF OBJECT_ID('dbo.RageMoment', 'U') IS NOT NULL DROP TABLE dbo.RageMoment;
GO
IF OBJECT_ID('dbo.FilmCredit', 'U') IS NOT NULL DROP TABLE dbo.FilmCredit;
GO

IF OBJECT_ID('dbo.Film', 'U') IS NOT NULL DROP TABLE dbo.Film;
GO
IF OBJECT_ID('dbo.Person', 'U') IS NOT NULL DROP TABLE dbo.Person;
GO

-- Lookup tables last
IF OBJECT_ID('dbo.AwardResult', 'U') IS NOT NULL DROP TABLE dbo.AwardResult;
GO
IF OBJECT_ID('dbo.AwardType', 'U') IS NOT NULL DROP TABLE dbo.AwardType;
GO
IF OBJECT_ID('dbo.RatingSource', 'U') IS NOT NULL DROP TABLE dbo.RatingSource;
GO
IF OBJECT_ID('dbo.ProductionCompany', 'U') IS NOT NULL DROP TABLE dbo.ProductionCompany;
GO
IF OBJECT_ID('dbo.Genre', 'U') IS NOT NULL DROP TABLE dbo.Genre;
GO
IF OBJECT_ID('dbo.ActingRoleClass', 'U') IS NOT NULL DROP TABLE dbo.ActingRoleClass;
GO
IF OBJECT_ID('dbo.RoleType', 'U') IS NOT NULL DROP TABLE dbo.RoleType;
GO

------------------------------------------------------------
-- UP: METADATA (tables, PK/unique/check; FKs added after)
------------------------------------------------------------

-- Lookups
CREATE TABLE dbo.RoleType (
    RoleTypeID   INT IDENTITY(1,1) NOT NULL,
    RoleTypeName NVARCHAR(50) NOT NULL,
    CONSTRAINT pk_RoleType PRIMARY KEY (RoleTypeID),
    CONSTRAINT uq_RoleTypeName UNIQUE (RoleTypeName)
);
GO

CREATE TABLE dbo.ActingRoleClass (
    ActingRoleClassID INT IDENTITY(1,1) NOT NULL,
    RoleClassName     NVARCHAR(50) NOT NULL,
    CONSTRAINT pk_ActingRoleClass PRIMARY KEY (ActingRoleClassID),
    CONSTRAINT uq_ActingRoleClassName UNIQUE (RoleClassName)
);
GO

CREATE TABLE dbo.Genre (
    GenreID   INT IDENTITY(1,1) NOT NULL,
    GenreName NVARCHAR(50) NOT NULL,
    CONSTRAINT pk_Genre PRIMARY KEY (GenreID),
    CONSTRAINT uq_GenreName UNIQUE (GenreName)
);
GO

CREATE TABLE dbo.ProductionCompany (
    ProductionCompanyID INT IDENTITY(1,1) NOT NULL,
    CompanyName         NVARCHAR(200) NOT NULL,
    CONSTRAINT pk_ProductionCompany PRIMARY KEY (ProductionCompanyID),
    CONSTRAINT uq_CompanyName UNIQUE (CompanyName)
);
GO

CREATE TABLE dbo.RatingSource (
    RatingSourceID INT IDENTITY(1,1) NOT NULL,
    SourceName     NVARCHAR(100) NOT NULL,
    CONSTRAINT pk_RatingSource PRIMARY KEY (RatingSourceID),
    CONSTRAINT uq_SourceName UNIQUE (SourceName)
);
GO

CREATE TABLE dbo.AwardType (
    AwardTypeID   INT IDENTITY(1,1) NOT NULL,
    AwardTypeName NVARCHAR(100) NOT NULL,
    CONSTRAINT pk_AwardType PRIMARY KEY (AwardTypeID),
    CONSTRAINT uq_AwardTypeName UNIQUE (AwardTypeName)
);
GO

CREATE TABLE dbo.AwardResult (
    AwardResultID INT IDENTITY(1,1) NOT NULL,
    ResultName    NVARCHAR(30) NOT NULL,
    CONSTRAINT pk_AwardResult PRIMARY KEY (AwardResultID),
    CONSTRAINT uq_ResultName UNIQUE (ResultName)
);
GO

-- Core
CREATE TABLE dbo.Person (
    PersonID INT IDENTITY(1,1) NOT NULL,
    FullName NVARCHAR(200) NOT NULL,
    CONSTRAINT pk_Person PRIMARY KEY (PersonID),
    CONSTRAINT uq_Person_FullName UNIQUE (FullName)
);
GO

CREATE TABLE dbo.Film (
    FilmID                 INT IDENTITY(1,1) NOT NULL,
    Title                  NVARCHAR(300) NOT NULL,
    ReleaseDate            DATE NULL,
    RuntimeMinutes         INT NULL,
    MPAARating             NVARCHAR(10) NULL,
    Description            NVARCHAR(MAX) NULL,
    CageRageDescription    NVARCHAR(1000) NULL,
    DefiningCharacteristic NVARCHAR(500) NULL,
    CONSTRAINT pk_Film PRIMARY KEY (FilmID),
    CONSTRAINT uq_Film_Title_ReleaseDate UNIQUE (Title, ReleaseDate)
);
GO

CREATE TABLE dbo.RageMoment (
    RageMomentID     INT IDENTITY(1,1) NOT NULL,
    FilmID           INT NOT NULL,
    TimestampSeconds INT NOT NULL,
    Description      NVARCHAR(1000) NULL,
    CONSTRAINT pk_RageMoment PRIMARY KEY (RageMomentID),
    CONSTRAINT ck_RageMoment_Timestamp CHECK (TimestampSeconds >= 0)
);
GO

CREATE TABLE dbo.FilmGenre (
    FilmID  INT NOT NULL,
    GenreID INT NOT NULL,
    CONSTRAINT pk_FilmGenre PRIMARY KEY (FilmID, GenreID)
);
GO

CREATE TABLE dbo.FilmProductionCompany (
    FilmID              INT NOT NULL,
    ProductionCompanyID INT NOT NULL,
    CONSTRAINT pk_FilmProductionCompany PRIMARY KEY (FilmID, ProductionCompanyID)
);
GO

CREATE TABLE dbo.FilmCredit (
    FilmCreditID      INT IDENTITY(1,1) NOT NULL,
    FilmID            INT NOT NULL,
    PersonID          INT NOT NULL,
    RoleTypeID        INT NOT NULL,
    ActingRoleClassID INT NULL,
    CharacterName     NVARCHAR(200) NULL,
    BillingOrder      INT NULL,
    CONSTRAINT pk_FilmCredit PRIMARY KEY (FilmCreditID),
    CONSTRAINT ck_FilmCredit_BillingOrder CHECK (BillingOrder IS NULL OR BillingOrder > 0)
);
GO

CREATE TABLE dbo.FilmRating (
    FilmRatingID   INT IDENTITY(1,1) NOT NULL,
    FilmID         INT NOT NULL,
    RatingSourceID INT NOT NULL,
    CriticScore    INT NULL,
    AudienceScore  INT NULL,
    RatingDate     DATE NULL,
    CONSTRAINT pk_FilmRating PRIMARY KEY (FilmRatingID),
    CONSTRAINT uq_FilmRating_Film_Source UNIQUE (FilmID, RatingSourceID),
    CONSTRAINT ck_CriticScore CHECK (CriticScore IS NULL OR (CriticScore BETWEEN 0 AND 100)),
    CONSTRAINT ck_AudienceScore CHECK (AudienceScore IS NULL OR (AudienceScore BETWEEN 0 AND 100))
);
GO

CREATE TABLE dbo.FilmFinancials (
    FilmID            INT NOT NULL,
    BudgetUSD         DECIMAL(19,2) NULL,
    OpeningWeekendUSD DECIMAL(19,2) NULL,
    TotalBoxOfficeUSD DECIMAL(19,2) NULL,
    CommercialOutcome NVARCHAR(30) NULL,
    CONSTRAINT pk_FilmFinancials PRIMARY KEY (FilmID),
    CONSTRAINT ck_FilmFinancials_NonNeg CHECK (
        (BudgetUSD IS NULL OR BudgetUSD >= 0) AND
        (OpeningWeekendUSD IS NULL OR OpeningWeekendUSD >= 0) AND
        (TotalBoxOfficeUSD IS NULL OR TotalBoxOfficeUSD >= 0)
    )
);
GO

CREATE TABLE dbo.FilmAward (
    FilmAwardID   INT IDENTITY(1,1) NOT NULL,
    FilmID        INT NOT NULL,
    AwardTypeID   INT NOT NULL,
    AwardResultID INT NOT NULL,
    Category      NVARCHAR(200) NOT NULL,
    AwardYear     SMALLINT NULL,
    Notes         NVARCHAR(500) NULL,
    CONSTRAINT pk_FilmAward PRIMARY KEY (FilmAwardID),
    CONSTRAINT ck_AwardYear CHECK (AwardYear IS NULL OR (AwardYear BETWEEN 1888 AND 2100))
);
GO

------------------------------------------------------------
-- UP: METADATA (foreign keys added after table creation)
------------------------------------------------------------

ALTER TABLE dbo.RageMoment
ADD CONSTRAINT fk_RageMoment_Film
FOREIGN KEY (FilmID) REFERENCES dbo.Film(FilmID);
GO

ALTER TABLE dbo.FilmGenre
ADD CONSTRAINT fk_FilmGenre_Film
FOREIGN KEY (FilmID) REFERENCES dbo.Film(FilmID);
GO

ALTER TABLE dbo.FilmGenre
ADD CONSTRAINT fk_FilmGenre_Genre
FOREIGN KEY (GenreID) REFERENCES dbo.Genre(GenreID);
GO

ALTER TABLE dbo.FilmProductionCompany
ADD CONSTRAINT fk_FPC_Film
FOREIGN KEY (FilmID) REFERENCES dbo.Film(FilmID);
GO

ALTER TABLE dbo.FilmProductionCompany
ADD CONSTRAINT fk_FPC_ProductionCompany
FOREIGN KEY (ProductionCompanyID) REFERENCES dbo.ProductionCompany(ProductionCompanyID);
GO

ALTER TABLE dbo.FilmCredit
ADD CONSTRAINT fk_FilmCredit_Film
FOREIGN KEY (FilmID) REFERENCES dbo.Film(FilmID);
GO

ALTER TABLE dbo.FilmCredit
ADD CONSTRAINT fk_FilmCredit_Person
FOREIGN KEY (PersonID) REFERENCES dbo.Person(PersonID);
GO

ALTER TABLE dbo.FilmCredit
ADD CONSTRAINT fk_FilmCredit_RoleType
FOREIGN KEY (RoleTypeID) REFERENCES dbo.RoleType(RoleTypeID);
GO

ALTER TABLE dbo.FilmCredit
ADD CONSTRAINT fk_FilmCredit_ActingRoleClass
FOREIGN KEY (ActingRoleClassID) REFERENCES dbo.ActingRoleClass(ActingRoleClassID);
GO

ALTER TABLE dbo.FilmRating
ADD CONSTRAINT fk_FilmRating_Film
FOREIGN KEY (FilmID) REFERENCES dbo.Film(FilmID);
GO

ALTER TABLE dbo.FilmRating
ADD CONSTRAINT fk_FilmRating_RatingSource
FOREIGN KEY (RatingSourceID) REFERENCES dbo.RatingSource(RatingSourceID);
GO

ALTER TABLE dbo.FilmFinancials
ADD CONSTRAINT fk_FilmFinancials_Film
FOREIGN KEY (FilmID) REFERENCES dbo.Film(FilmID);
GO

ALTER TABLE dbo.FilmAward
ADD CONSTRAINT fk_FilmAward_Film
FOREIGN KEY (FilmID) REFERENCES dbo.Film(FilmID);
GO

ALTER TABLE dbo.FilmAward
ADD CONSTRAINT fk_FilmAward_AwardType
FOREIGN KEY (AwardTypeID) REFERENCES dbo.AwardType(AwardTypeID);
GO

ALTER TABLE dbo.FilmAward
ADD CONSTRAINT fk_FilmAward_AwardResult
FOREIGN KEY (AwardResultID) REFERENCES dbo.AwardResult(AwardResultID);
GO

------------------------------------------------------------
-- UP: DATA (initial state)
-- Keep this SMALL (lookups + 1 film + Cage + 1 rage moment)
------------------------------------------------------------

INSERT INTO dbo.RoleType (RoleTypeName)
SELECT v.RoleTypeName
FROM (VALUES (N'Actor'), (N'Director'), (N'Producer')) v(RoleTypeName)
WHERE NOT EXISTS (SELECT 1 FROM dbo.RoleType rt WHERE rt.RoleTypeName = v.RoleTypeName);
GO

INSERT INTO dbo.ActingRoleClass (RoleClassName)
SELECT v.RoleClassName
FROM (VALUES (N'Lead'), (N'Supporting'), (N'Antagonist'), (N'Romantic Interest'), (N'Bit Part')) v(RoleClassName)
WHERE NOT EXISTS (SELECT 1 FROM dbo.ActingRoleClass a WHERE a.RoleClassName = v.RoleClassName);
GO

INSERT INTO dbo.Genre (GenreName)
SELECT v.GenreName
FROM (VALUES (N'Action'), (N'Comedy'), (N'Drama'), (N'Thriller')) v(GenreName)
WHERE NOT EXISTS (SELECT 1 FROM dbo.Genre g WHERE g.GenreName = v.GenreName);
GO

INSERT INTO dbo.RatingSource (SourceName)
SELECT v.SourceName
FROM (VALUES (N'Rotten Tomatoes'), (N'IMDb')) v(SourceName)
WHERE NOT EXISTS (SELECT 1 FROM dbo.RatingSource rs WHERE rs.SourceName = v.SourceName);
GO

INSERT INTO dbo.AwardType (AwardTypeName)
SELECT v.AwardTypeName
FROM (VALUES (N'Academy Awards'), (N'Golden Globes'), (N'Golden Raspberry Awards')) v(AwardTypeName)
WHERE NOT EXISTS (SELECT 1 FROM dbo.AwardType a WHERE a.AwardTypeName = v.AwardTypeName);
GO

INSERT INTO dbo.AwardResult (ResultName)
SELECT v.ResultName
FROM (VALUES (N'Win'), (N'Loss'), (N'Nominee')) v(ResultName)
WHERE NOT EXISTS (SELECT 1 FROM dbo.AwardResult ar WHERE ar.ResultName = v.ResultName);
GO

-- Minimal demo data
IF NOT EXISTS (SELECT 1 FROM dbo.Person WHERE FullName = N'Nicolas Cage')
    INSERT INTO dbo.Person (FullName) VALUES (N'Nicolas Cage');
GO

IF NOT EXISTS (SELECT 1 FROM dbo.Film WHERE Title = N'Face/Off' AND ReleaseDate = CONVERT(date,'1997-06-27'))
    INSERT INTO dbo.Film (
        Title,
        ReleaseDate,
        RuntimeMinutes,
        MPAARating,
        Description,
        CageRageDescription,
        DefiningCharacteristic
    )
    VALUES (
        N'Face/Off',
        CONVERT(date,'1997-06-27'),
        138,
        N'R',
        N'An FBI agent and a terrorist undergo an experimental face-swapping procedure, triggering a violent identity war.',
        N'Airport hangar showdown',
        N'Iconic split-personality switch'
    );
GO

-- Credit: Cage is Lead Actor
INSERT INTO dbo.FilmCredit (FilmID, PersonID, RoleTypeID, ActingRoleClassID, CharacterName, BillingOrder)
SELECT f.FilmID, p.PersonID, rt.RoleTypeID, arc.ActingRoleClassID, N'Castor Troy / Sean Archer', 1
FROM dbo.Film f
JOIN dbo.Person p ON p.FullName = N'Nicolas Cage'
JOIN dbo.RoleType rt ON rt.RoleTypeName = N'Actor'
JOIN dbo.ActingRoleClass arc ON arc.RoleClassName = N'Lead'
WHERE f.Title = N'Face/Off' AND f.ReleaseDate = CONVERT(date,'1997-06-27')
  AND NOT EXISTS (
      SELECT 1 FROM dbo.FilmCredit fc
      WHERE fc.FilmID = f.FilmID AND fc.PersonID = p.PersonID AND fc.RoleTypeID = rt.RoleTypeID
  );
GO

-- One Rage Moment (timestamp example)
INSERT INTO dbo.RageMoment (FilmID, TimestampSeconds, Description)
SELECT f.FilmID, 5400, N'Full-volume confrontation / intensity spike'
FROM dbo.Film f
WHERE f.Title = N'Face/Off' AND f.ReleaseDate = CONVERT(date,'1997-06-27')
  AND NOT EXISTS (
      SELECT 1 FROM dbo.RageMoment rm
      WHERE rm.FilmID = f.FilmID AND rm.TimestampSeconds = 5400
  );
GO

------------------------------------------------------------
-- VERIFY (show evidence script worked)
------------------------------------------------------------
SELECT name FROM sys.tables ORDER BY name;
GO

SELECT TOP 50 * FROM dbo.RoleType ORDER BY RoleTypeName;
SELECT TOP 50 * FROM dbo.Person ORDER BY FullName;
SELECT TOP 50 * FROM dbo.Film ORDER BY ReleaseDate;
SELECT TOP 50 f.Title, rm.TimestampSeconds, rm.Description
FROM dbo.RageMoment rm JOIN dbo.Film f ON f.FilmID = rm.FilmID
ORDER BY f.Title, rm.TimestampSeconds;
GO
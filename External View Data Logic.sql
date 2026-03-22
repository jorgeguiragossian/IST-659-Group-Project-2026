/* =========================================================
   nicmdb-external-up-down.sql
   Purpose: External Data Model (Views + Search Procedures)
   Pattern: UP / DOWN / VERIFY (single migration file)
   Assumes: Script #1 and Script #2 already executed
   ========================================================= */

------------------------------------------------------------
-- UP: Switch Context
------------------------------------------------------------
IF DB_ID('NicMDB') IS NULL
BEGIN
    RAISERROR('NicMDB database not found. Run Script #1 first.', 16, 1);
    RETURN;
END
GO

USE NicMDB;
GO

------------------------------------------------------------
-- DOWN: Drop external objects (soft drop)
------------------------------------------------------------

IF OBJECT_ID('dbo.v_MovieProfiler', 'V') IS NOT NULL
    DROP VIEW dbo.v_MovieProfiler;
GO

IF OBJECT_ID('dbo.v_ActorSearch', 'V') IS NOT NULL
    DROP VIEW dbo.v_ActorSearch;
GO

IF OBJECT_ID('dbo.v_RageCage', 'V') IS NOT NULL
    DROP VIEW dbo.v_RageCage;
GO

IF OBJECT_ID('dbo.sp_SearchMovie', 'P') IS NOT NULL
    DROP PROCEDURE dbo.sp_SearchMovie;
GO

IF OBJECT_ID('dbo.sp_SearchActor', 'P') IS NOT NULL
    DROP PROCEDURE dbo.sp_SearchActor;
GO

------------------------------------------------------------
-- UP: Create Views (External Model Layer)
------------------------------------------------------------

/* ===========================================
   VIEW 1: Movie Profiler
   Returns aggregated film-level information
   =========================================== */
CREATE VIEW dbo.v_MovieProfiler
AS
SELECT
    f.FilmID,
    f.Title,
    f.ReleaseDate,
    f.DefiningCharacteristic,
    STRING_AGG(DISTINCT g.GenreName, ', ') AS Genres,
    STRING_AGG(DISTINCT pc.CompanyName, ', ') AS ProductionCompanies,
    MAX(fr.CriticScore) AS CriticScore,
    MAX(fr.AudienceScore) AS AudienceScore,
    ff.BudgetUSD,
    ff.TotalBoxOfficeUSD,
    ff.CommercialOutcome
FROM dbo.Film f
LEFT JOIN dbo.FilmGenre fg ON fg.FilmID = f.FilmID
LEFT JOIN dbo.Genre g ON g.GenreID = fg.GenreID
LEFT JOIN dbo.FilmProductionCompany fpc ON fpc.FilmID = f.FilmID
LEFT JOIN dbo.ProductionCompany pc ON pc.ProductionCompanyID = fpc.ProductionCompanyID
LEFT JOIN dbo.FilmRating fr ON fr.FilmID = f.FilmID
LEFT JOIN dbo.FilmFinancials ff ON ff.FilmID = f.FilmID
GROUP BY
    f.FilmID,
    f.Title,
    f.ReleaseDate,
    f.DefiningCharacteristic,
    ff.BudgetUSD,
    ff.TotalBoxOfficeUSD,
    ff.CommercialOutcome;
GO


/* ===========================================
   VIEW 2: Actor Search
   Returns collaborators who worked with Cage
   =========================================== */
CREATE VIEW dbo.v_ActorSearch
AS
SELECT
    p.FullName AS Collaborator,
    f.Title,
    f.ReleaseDate,
    rt.RoleTypeName,
    arc.RoleClassName,
    fc.CharacterName
FROM dbo.FilmCredit fc
JOIN dbo.Person p ON p.PersonID = fc.PersonID
JOIN dbo.Film f ON f.FilmID = fc.FilmID
JOIN dbo.RoleType rt ON rt.RoleTypeID = fc.RoleTypeID
LEFT JOIN dbo.ActingRoleClass arc ON arc.ActingRoleClassID = fc.ActingRoleClassID
WHERE f.FilmID IN (
    SELECT DISTINCT fc2.FilmID
    FROM dbo.FilmCredit fc2
    JOIN dbo.Person p2 ON p2.PersonID = fc2.PersonID
    WHERE p2.FullName = N'Nicolas Cage'
)
AND p.FullName <> N'Nicolas Cage';
GO


/* ===========================================
   VIEW 3: Rage Cage
   Returns rage timestamps per film
   =========================================== */
CREATE VIEW dbo.v_RageCage
AS
SELECT
    f.Title,
    f.ReleaseDate,
    rm.TimestampSeconds,
    rm.Description
FROM dbo.RageMoment rm
JOIN dbo.Film f ON f.FilmID = rm.FilmID;
GO


------------------------------------------------------------
-- UP: Stored Procedures (Optional Search Logic)
------------------------------------------------------------

/* Movie Search */
CREATE PROCEDURE dbo.sp_SearchMovie
    @Title NVARCHAR(300)
AS
BEGIN
    SELECT *
    FROM dbo.v_MovieProfiler
    WHERE Title LIKE '%' + @Title + '%';
END;
GO


/ * Actor Search */
CREATE PROCEDURE dbo.sp_SearchActor
    @ActorName NVARCHAR(200)
AS
BEGIN
    SELECT *
    FROM dbo.v_ActorSearch
    WHERE Collaborator LIKE '%' + @ActorName + '%';
END;
GO

------------------------------------------------------------
-- VERIFY
------------------------------------------------------------

SELECT TOP 10 * FROM dbo.v_MovieProfiler ORDER BY ReleaseDate DESC;
GO

SELECT TOP 10 * FROM dbo.v_ActorSearch ORDER BY ReleaseDate DESC;
GO

SELECT TOP 10 * FROM dbo.v_RageCage ORDER BY Title;
GO
/* =========================================================
   nicmdb-admin-up-down.sql
   Purpose: Admin stored procedures for maintaining NicMDB
   Pattern: single-file migration with UP / DOWN / VERIFY
   Assumes: Script #1 already executed
   ========================================================= */

------------------------------------------------------------
-- UP: Switch context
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
-- DOWN: Drop admin procedures (soft drop)
------------------------------------------------------------

IF OBJECT_ID('dbo.sp_UpsertFilm', 'P') IS NOT NULL
    DROP PROCEDURE dbo.sp_UpsertFilm;
GO

IF OBJECT_ID('dbo.sp_AddFilmPersonRole', 'P') IS NOT NULL
    DROP PROCEDURE dbo.sp_AddFilmPersonRole;
GO

IF OBJECT_ID('dbo.sp_AddFilmGenre', 'P') IS NOT NULL
    DROP PROCEDURE dbo.sp_AddFilmGenre;
GO

IF OBJECT_ID('dbo.sp_AddFilmProductionCompany', 'P') IS NOT NULL
    DROP PROCEDURE dbo.sp_AddFilmProductionCompany;
GO

IF OBJECT_ID('dbo.sp_AddFilmFinancials', 'P') IS NOT NULL
    DROP PROCEDURE dbo.sp_AddFilmFinancials;
GO

IF OBJECT_ID('dbo.sp_AddFilmAward', 'P') IS NOT NULL
    DROP PROCEDURE dbo.sp_AddFilmAward;
GO

------------------------------------------------------------
-- UP: Create admin procedures
------------------------------------------------------------

/* =========================================================
   sp_UpsertFilm
   Inserts a new film or updates an existing one
   ========================================================= */

CREATE PROCEDURE dbo.sp_UpsertFilm
    @Title NVARCHAR(300),
    @ReleaseDate DATE,
    @Description NVARCHAR(MAX) = NULL,
    @CageRageDescription NVARCHAR(1000) = NULL,
    @DefiningCharacteristic NVARCHAR(500) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM dbo.Film
        WHERE Title = @Title
          AND ReleaseDate = @ReleaseDate
    )
    BEGIN
        UPDATE dbo.Film
        SET Description = @Description,
            CageRageDescription = @CageRageDescription,
            DefiningCharacteristic = @DefiningCharacteristic
        WHERE Title = @Title
          AND ReleaseDate = @ReleaseDate;
    END
    ELSE
    BEGIN
        INSERT INTO dbo.Film
            (Title, ReleaseDate, Description, CageRageDescription, DefiningCharacteristic)
        VALUES
            (@Title, @ReleaseDate, @Description, @CageRageDescription, @DefiningCharacteristic);
    END

    SELECT
        FilmID,
        Title,
        ReleaseDate,
        Description,
        CageRageDescription,
        DefiningCharacteristic
    FROM dbo.Film
    WHERE Title = @Title
      AND ReleaseDate = @ReleaseDate;
END;
GO


/* =========================================================
   sp_AddFilmPersonRole
   Adds or updates a film credit and creates Person if needed
   ========================================================= */
CREATE PROCEDURE dbo.sp_AddFilmPersonRole
    @FilmTitle NVARCHAR(300),
    @FilmReleaseDate DATE,
    @PersonFullName NVARCHAR(200),
    @RoleTypeName NVARCHAR(50),
    @ActingRoleClassName NVARCHAR(50) = NULL,
    @CharacterName NVARCHAR(200) = NULL,
    @BillingOrder INT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @FilmID INT;
    DECLARE @PersonID INT;
    DECLARE @RoleTypeID INT;
    DECLARE @ActingRoleClassID INT = NULL;

    SELECT @FilmID = FilmID
    FROM dbo.Film
    WHERE Title = @FilmTitle
      AND ReleaseDate = @FilmReleaseDate;

    IF @FilmID IS NULL
    BEGIN
        RAISERROR('Film not found. Add the film first using sp_UpsertFilm.', 16, 1);
        RETURN;
    END

    IF NOT EXISTS (
        SELECT 1
        FROM dbo.Person
        WHERE FullName = @PersonFullName
    )
    BEGIN
        INSERT INTO dbo.Person (FullName)
        VALUES (@PersonFullName);
    END

    SELECT @PersonID = PersonID
    FROM dbo.Person
    WHERE FullName = @PersonFullName;

    SELECT @RoleTypeID = RoleTypeID
    FROM dbo.RoleType
    WHERE RoleTypeName = @RoleTypeName;

    IF @RoleTypeID IS NULL
    BEGIN
        RAISERROR('RoleType not found in dbo.RoleType.', 16, 1);
        RETURN;
    END

    IF @ActingRoleClassName IS NOT NULL
    BEGIN
        SELECT @ActingRoleClassID = ActingRoleClassID
        FROM dbo.ActingRoleClass
        WHERE RoleClassName = @ActingRoleClassName;

        IF @ActingRoleClassID IS NULL
        BEGIN
            RAISERROR('ActingRoleClass not found in dbo.ActingRoleClass.', 16, 1);
            RETURN;
        END
    END

    IF NOT EXISTS (
        SELECT 1
        FROM dbo.FilmCredit
        WHERE FilmID = @FilmID
          AND PersonID = @PersonID
          AND RoleTypeID = @RoleTypeID
    )
    BEGIN
        INSERT INTO dbo.FilmCredit
            (FilmID, PersonID, RoleTypeID, ActingRoleClassID, CharacterName, BillingOrder)
        VALUES
            (@FilmID, @PersonID, @RoleTypeID, @ActingRoleClassID, @CharacterName, @BillingOrder);
    END
    ELSE
    BEGIN
        UPDATE dbo.FilmCredit
        SET ActingRoleClassID = @ActingRoleClassID,
            CharacterName = @CharacterName,
            BillingOrder = @BillingOrder
        WHERE FilmID = @FilmID
          AND PersonID = @PersonID
          AND RoleTypeID = @RoleTypeID;
    END

    SELECT
        fc.FilmCreditID,
        f.Title,
        p.FullName,
        rt.RoleTypeName,
        arc.RoleClassName,
        fc.CharacterName,
        fc.BillingOrder
    FROM dbo.FilmCredit fc
    JOIN dbo.Film f ON f.FilmID = fc.FilmID
    JOIN dbo.Person p ON p.PersonID = fc.PersonID
    JOIN dbo.RoleType rt ON rt.RoleTypeID = fc.RoleTypeID
    LEFT JOIN dbo.ActingRoleClass arc ON arc.ActingRoleClassID = fc.ActingRoleClassID
    WHERE fc.FilmID = @FilmID
      AND fc.PersonID = @PersonID
      AND fc.RoleTypeID = @RoleTypeID;
END;
GO


/* =========================================================
   sp_AddFilmGenre
   Adds a genre to a film and creates genre if needed
   ========================================================= */
CREATE PROCEDURE dbo.sp_AddFilmGenre
    @FilmTitle NVARCHAR(300),
    @FilmReleaseDate DATE,
    @GenreName NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @FilmID INT;
    DECLARE @GenreID INT;

    SELECT @FilmID = FilmID
    FROM dbo.Film
    WHERE Title = @FilmTitle
      AND ReleaseDate = @FilmReleaseDate;

    IF @FilmID IS NULL
    BEGIN
        RAISERROR('Film not found. Add the film first using sp_UpsertFilm.', 16, 1);
        RETURN;
    END

    IF NOT EXISTS (
        SELECT 1
        FROM dbo.Genre
        WHERE GenreName = @GenreName
    )
    BEGIN
        INSERT INTO dbo.Genre (GenreName)
        VALUES (@GenreName);
    END

    SELECT @GenreID = GenreID
    FROM dbo.Genre
    WHERE GenreName = @GenreName;

    IF NOT EXISTS (
        SELECT 1
        FROM dbo.FilmGenre
        WHERE FilmID = @FilmID
          AND GenreID = @GenreID
    )
    BEGIN
        INSERT INTO dbo.FilmGenre (FilmID, GenreID)
        VALUES (@FilmID, @GenreID);
    END

    SELECT f.Title, g.GenreName
    FROM dbo.FilmGenre fg
    JOIN dbo.Film f ON f.FilmID = fg.FilmID
    JOIN dbo.Genre g ON g.GenreID = fg.GenreID
    WHERE fg.FilmID = @FilmID
      AND fg.GenreID = @GenreID;
END;
GO


/* =========================================================
   sp_AddFilmProductionCompany
   Adds a production company to a film and creates company if needed
   ========================================================= */
CREATE PROCEDURE dbo.sp_AddFilmProductionCompany
    @FilmTitle NVARCHAR(300),
    @FilmReleaseDate DATE,
    @CompanyName NVARCHAR(200)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @FilmID INT;
    DECLARE @ProductionCompanyID INT;

    SELECT @FilmID = FilmID
    FROM dbo.Film
    WHERE Title = @FilmTitle
      AND ReleaseDate = @FilmReleaseDate;

    IF @FilmID IS NULL
    BEGIN
        RAISERROR('Film not found. Add the film first using sp_UpsertFilm.', 16, 1);
        RETURN;
    END

    IF NOT EXISTS (
        SELECT 1
        FROM dbo.ProductionCompany
        WHERE CompanyName = @CompanyName
    )
    BEGIN
        INSERT INTO dbo.ProductionCompany (CompanyName)
        VALUES (@CompanyName);
    END

    SELECT @ProductionCompanyID = ProductionCompanyID
    FROM dbo.ProductionCompany
    WHERE CompanyName = @CompanyName;

    IF NOT EXISTS (
        SELECT 1
        FROM dbo.FilmProductionCompany
        WHERE FilmID = @FilmID
          AND ProductionCompanyID = @ProductionCompanyID
    )
    BEGIN
        INSERT INTO dbo.FilmProductionCompany (FilmID, ProductionCompanyID)
        VALUES (@FilmID, @ProductionCompanyID);
    END

    SELECT f.Title, pc.CompanyName
    FROM dbo.FilmProductionCompany fpc
    JOIN dbo.Film f ON f.FilmID = fpc.FilmID
    JOIN dbo.ProductionCompany pc ON pc.ProductionCompanyID = fpc.ProductionCompanyID
    WHERE fpc.FilmID = @FilmID
      AND fpc.ProductionCompanyID = @ProductionCompanyID;
END;
GO


/* =========================================================
   sp_AddFilmFinancials
   Inserts or updates film financials
   ========================================================= */
CREATE PROCEDURE dbo.sp_AddFilmFinancials
    @FilmTitle NVARCHAR(300),
    @FilmReleaseDate DATE,
    @BudgetUSD DECIMAL(19,2) = NULL,
    @OpeningWeekendUSD DECIMAL(19,2) = NULL,
    @TotalBoxOfficeUSD DECIMAL(19,2) = NULL,
    @CommercialOutcome NVARCHAR(30) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @FilmID INT;

    SELECT @FilmID = FilmID
    FROM dbo.Film
    WHERE Title = @FilmTitle
      AND ReleaseDate = @FilmReleaseDate;

    IF @FilmID IS NULL
    BEGIN
        RAISERROR('Film not found. Add the film first using sp_UpsertFilm.', 16, 1);
        RETURN;
    END

    IF EXISTS (
        SELECT 1
        FROM dbo.FilmFinancials
        WHERE FilmID = @FilmID
    )
    BEGIN
        UPDATE dbo.FilmFinancials
        SET BudgetUSD = @BudgetUSD,
            OpeningWeekendUSD = @OpeningWeekendUSD,
            TotalBoxOfficeUSD = @TotalBoxOfficeUSD,
            CommercialOutcome = @CommercialOutcome
        WHERE FilmID = @FilmID;
    END
    ELSE
    BEGIN
        INSERT INTO dbo.FilmFinancials
            (FilmID, BudgetUSD, OpeningWeekendUSD, TotalBoxOfficeUSD, CommercialOutcome)
        VALUES
            (@FilmID, @BudgetUSD, @OpeningWeekendUSD, @TotalBoxOfficeUSD, @CommercialOutcome);
    END

    SELECT f.Title, ff.*
    FROM dbo.FilmFinancials ff
    JOIN dbo.Film f ON f.FilmID = ff.FilmID
    WHERE ff.FilmID = @FilmID;
END;
GO


/* =========================================================
   sp_AddFilmAward
   Adds a film award and creates lookup values if needed
   ========================================================= */
CREATE PROCEDURE dbo.sp_AddFilmAward
    @FilmTitle NVARCHAR(300),
    @FilmReleaseDate DATE,
    @AwardTypeName NVARCHAR(100),
    @ResultName NVARCHAR(30),
    @Category NVARCHAR(200),
    @AwardYear SMALLINT = NULL,
    @Notes NVARCHAR(500) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @FilmID INT;
    DECLARE @AwardTypeID INT;
    DECLARE @AwardResultID INT;

    SELECT @FilmID = FilmID
    FROM dbo.Film
    WHERE Title = @FilmTitle
      AND ReleaseDate = @FilmReleaseDate;

    IF @FilmID IS NULL
    BEGIN
        RAISERROR('Film not found. Add the film first using sp_UpsertFilm.', 16, 1);
        RETURN;
    END

    IF NOT EXISTS (
        SELECT 1
        FROM dbo.AwardType
        WHERE AwardTypeName = @AwardTypeName
    )
    BEGIN
        INSERT INTO dbo.AwardType (AwardTypeName)
        VALUES (@AwardTypeName);
    END

    IF NOT EXISTS (
        SELECT 1
        FROM dbo.AwardResult
        WHERE ResultName = @ResultName
    )
    BEGIN
        INSERT INTO dbo.AwardResult (ResultName)
        VALUES (@ResultName);
    END

    SELECT @AwardTypeID = AwardTypeID
    FROM dbo.AwardType
    WHERE AwardTypeName = @AwardTypeName;

    SELECT @AwardResultID = AwardResultID
    FROM dbo.AwardResult
    WHERE ResultName = @ResultName;

    IF NOT EXISTS (
        SELECT 1
        FROM dbo.FilmAward
        WHERE FilmID = @FilmID
          AND AwardTypeID = @AwardTypeID
          AND AwardResultID = @AwardResultID
          AND Category = @Category
          AND ISNULL(AwardYear, 0) = ISNULL(@AwardYear, 0)
    )
    BEGIN
        INSERT INTO dbo.FilmAward
            (FilmID, AwardTypeID, AwardResultID, Category, AwardYear, Notes)
        VALUES
            (@FilmID, @AwardTypeID, @AwardResultID, @Category, @AwardYear, @Notes);
    END

    SELECT
        f.Title,
        at.AwardTypeName,
        ar.ResultName,
        fa.Category,
        fa.AwardYear,
        fa.Notes
    FROM dbo.FilmAward fa
    JOIN dbo.Film f ON f.FilmID = fa.FilmID
    JOIN dbo.AwardType at ON at.AwardTypeID = fa.AwardTypeID
    JOIN dbo.AwardResult ar ON ar.AwardResultID = fa.AwardResultID
    WHERE fa.FilmID = @FilmID
      AND fa.AwardTypeID = @AwardTypeID
      AND fa.AwardResultID = @AwardResultID
      AND fa.Category = @Category
      AND ISNULL(fa.AwardYear, 0) = ISNULL(@AwardYear, 0);
END;
GO

------------------------------------------------------------
-- VERIFY
------------------------------------------------------------

SELECT name, type_desc
FROM sys.objects
WHERE name IN (
    'sp_UpsertFilm',
    'sp_AddFilmPersonRole',
    'sp_AddFilmGenre',
    'sp_AddFilmProductionCompany',
    'sp_AddFilmFinancials',
    'sp_AddFilmAward'
)
ORDER BY name;
GO
/* =========================================================
   nicmdb-migrate-curated-5films-up-down.sql
   Purpose: UP/DOWN migration to load 5 curated Nic Cage films
            + people + credits + genres + rage moments + financials
   Pattern: single-file migration w/ GO batches, soft checks,
            DOWN in reverse dependency order.
   Assumes: Script #1 already executed (schema + lookup seeds).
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
-- DOWN: Remove migrated data (child -> parent, FK-safe)
-- Scope: ONLY the 5 curated films + their related rows
------------------------------------------------------------

/* Identify the curated films by (Title, ReleaseDate) */
;WITH CuratedFilms AS (
    SELECT f.FilmID
    FROM dbo.Film f
    WHERE (f.Title = N'Face/Off'            AND f.ReleaseDate = CONVERT(date,'1997-06-27'))
       OR (f.Title = N'Con Air'             AND f.ReleaseDate = CONVERT(date,'1997-06-06'))
       OR (f.Title = N'The Rock'            AND f.ReleaseDate = CONVERT(date,'1996-06-07'))
       OR (f.Title = N'National Treasure'   AND f.ReleaseDate = CONVERT(date,'2004-11-19'))
       OR (f.Title = N'Mandy'               AND f.ReleaseDate = CONVERT(date,'2018-09-14'))
)
-- Child tables first
DELETE rm
FROM dbo.RageMoment rm
JOIN CuratedFilms cf ON cf.FilmID = rm.FilmID;
GO

;WITH CuratedFilms AS (
    SELECT f.FilmID
    FROM dbo.Film f
    WHERE (f.Title = N'Face/Off'            AND f.ReleaseDate = CONVERT(date,'1997-06-27'))
       OR (f.Title = N'Con Air'             AND f.ReleaseDate = CONVERT(date,'1997-06-06'))
       OR (f.Title = N'The Rock'            AND f.ReleaseDate = CONVERT(date,'1996-06-07'))
       OR (f.Title = N'National Treasure'   AND f.ReleaseDate = CONVERT(date,'2004-11-19'))
       OR (f.Title = N'Mandy'               AND f.ReleaseDate = CONVERT(date,'2018-09-14'))
)
DELETE ff
FROM dbo.FilmFinancials ff
JOIN CuratedFilms cf ON cf.FilmID = ff.FilmID;
GO

;WITH CuratedFilms AS (
    SELECT f.FilmID
    FROM dbo.Film f
    WHERE (f.Title = N'Face/Off'            AND f.ReleaseDate = CONVERT(date,'1997-06-27'))
       OR (f.Title = N'Con Air'             AND f.ReleaseDate = CONVERT(date,'1997-06-06'))
       OR (f.Title = N'The Rock'            AND f.ReleaseDate = CONVERT(date,'1996-06-07'))
       OR (f.Title = N'National Treasure'   AND f.ReleaseDate = CONVERT(date,'2004-11-19'))
       OR (f.Title = N'Mandy'               AND f.ReleaseDate = CONVERT(date,'2018-09-14'))
)
DELETE fg
FROM dbo.FilmGenre fg
JOIN CuratedFilms cf ON cf.FilmID = fg.FilmID;
GO

;WITH CuratedFilms AS (
    SELECT f.FilmID
    FROM dbo.Film f
    WHERE (f.Title = N'Face/Off'            AND f.ReleaseDate = CONVERT(date,'1997-06-27'))
       OR (f.Title = N'Con Air'             AND f.ReleaseDate = CONVERT(date,'1997-06-06'))
       OR (f.Title = N'The Rock'            AND f.ReleaseDate = CONVERT(date,'1996-06-07'))
       OR (f.Title = N'National Treasure'   AND f.ReleaseDate = CONVERT(date,'2004-11-19'))
       OR (f.Title = N'Mandy'               AND f.ReleaseDate = CONVERT(date,'2018-09-14'))
)
DELETE fpc
FROM dbo.FilmProductionCompany fpc
JOIN CuratedFilms cf ON cf.FilmID = fpc.FilmID;
GO

;WITH CuratedFilms AS (
    SELECT f.FilmID
    FROM dbo.Film f
    WHERE (f.Title = N'Face/Off'            AND f.ReleaseDate = CONVERT(date,'1997-06-27'))
       OR (f.Title = N'Con Air'             AND f.ReleaseDate = CONVERT(date,'1997-06-06'))
       OR (f.Title = N'The Rock'            AND f.ReleaseDate = CONVERT(date,'1996-06-07'))
       OR (f.Title = N'National Treasure'   AND f.ReleaseDate = CONVERT(date,'2004-11-19'))
       OR (f.Title = N'Mandy'               AND f.ReleaseDate = CONVERT(date,'2018-09-14'))
)
DELETE fc
FROM dbo.FilmCredit fc
JOIN CuratedFilms cf ON cf.FilmID = fc.FilmID;
GO

-- Parent: Films
DELETE FROM dbo.Film
WHERE (Title = N'Face/Off'            AND ReleaseDate = CONVERT(date,'1997-06-27'))
   OR (Title = N'Con Air'             AND ReleaseDate = CONVERT(date,'1997-06-06'))
   OR (Title = N'The Rock'            AND ReleaseDate = CONVERT(date,'1996-06-07'))
   OR (Title = N'National Treasure'   AND ReleaseDate = CONVERT(date,'2004-11-19'))
   OR (Title = N'Mandy'               AND ReleaseDate = CONVERT(date,'2018-09-14'));
GO

-- People inserted by Script #2 (do NOT remove Nicolas Cage; only delete if orphaned)
DELETE p
FROM dbo.Person p
WHERE p.FullName IN (
    N'John Travolta',
    N'John Malkovich',
    N'Sean Connery',
    N'Ed Harris',
    N'Diane Kruger',
    N'Pedro Pascal',
    N'Michael Bay',
    N'Simon West',
    N'Brian De Palma',
    N'Panos Cosmatos'
)
AND NOT EXISTS (SELECT 1 FROM dbo.FilmCredit fc WHERE fc.PersonID = p.PersonID);
GO

------------------------------------------------------------
-- UP: DATA (insert curated dataset)
------------------------------------------------------------

/* Films (idempotent insert) */
INSERT INTO dbo.Film (
    Title,
    ReleaseDate,
    RuntimeMinutes,
    MPAARating,
    Description,
    CageRageDescription,
    DefiningCharacteristic
)
SELECT
    v.Title,
    v.ReleaseDate,
    v.RuntimeMinutes,
    v.MPAARating,
    v.Description,
    v.CageRageDescription,
    v.DefiningCharacteristic
FROM (VALUES
 (N'Face/Off',          CONVERT(date,'1997-06-27'), 138, N'R',
  N'An FBI agent and a terrorist undergo an experimental face-swapping procedure, triggering a violent identity war.',
  N'Airport hangar confrontation',
  N'Split identity performance'),

 (N'Con Air',           CONVERT(date,'1997-06-06'), 115, N'R',
  N'A newly paroled Army Ranger is trapped aboard a prison transport plane taken over by dangerous convicts.',
  N'Plane rage escalation',
  N'Long hair and Southern drawl'),

 (N'The Rock',          CONVERT(date,'1996-06-07'), 136, N'R',
  N'A mild-mannered chemist and a former British spy must stop rogue Marines threatening San Francisco with chemical weapons.',
  N'Alcatraz standoff tension',
  N'Nerdy chemist hero'),

 (N'National Treasure', CONVERT(date,'2004-11-19'), 131, N'PG',
  N'A treasure hunter follows a trail of historical clues that leads to a legendary fortune hidden in plain sight.',
  N'Declaration heist intensity',
  N'Puzzle-solving patriot'),

 (N'Mandy',             CONVERT(date,'2018-09-14'), 121, N'R',
  N'A grieving man descends into a surreal and violent revenge quest after a cult destroys his peaceful life.',
  N'Chainsaw vengeance rampage',
  N'Psychedelic fury')
) v(Title, ReleaseDate, RuntimeMinutes, MPAARating, Description, CageRageDescription, DefiningCharacteristic)
WHERE NOT EXISTS (
    SELECT 1
    FROM dbo.Film f
    WHERE f.Title = v.Title
      AND f.ReleaseDate = v.ReleaseDate
);
GO

/* People (idempotent insert) */
INSERT INTO dbo.Person (FullName)
SELECT v.FullName
FROM (VALUES
 (N'Nicolas Cage'),
 (N'John Travolta'),
 (N'John Malkovich'),
 (N'Sean Connery'),
 (N'Ed Harris'),
 (N'Diane Kruger'),
 (N'Pedro Pascal'),
 (N'Michael Bay'),
 (N'Simon West'),
 (N'Brian De Palma'),
 (N'Panos Cosmatos')
) v(FullName)
WHERE NOT EXISTS (SELECT 1 FROM dbo.Person p WHERE p.FullName = v.FullName);
GO

/* Ensure any lookup rows exist (Genre + ProductionCompany) */
INSERT INTO dbo.Genre (GenreName)
SELECT v.GenreName
FROM (VALUES (N'Action'), (N'Comedy'), (N'Horror')) v(GenreName)
WHERE NOT EXISTS (SELECT 1 FROM dbo.Genre g WHERE g.GenreName = v.GenreName);
GO

INSERT INTO dbo.ProductionCompany (CompanyName)
SELECT v.CompanyName
FROM (VALUES (N'Touchstone Pictures'),
             (N'Jerry Bruckheimer Films'),
             (N'Saturn Films')) v(CompanyName)
WHERE NOT EXISTS (SELECT 1 FROM dbo.ProductionCompany pc WHERE pc.CompanyName = v.CompanyName);
GO

/* Genres (M:N) */
INSERT INTO dbo.FilmGenre (FilmID, GenreID)
SELECT f.FilmID, g.GenreID
FROM (VALUES
 (N'Face/Off',          CONVERT(date,'1997-06-27'), N'Action'),
 (N'Con Air',           CONVERT(date,'1997-06-06'), N'Action'),
 (N'The Rock',          CONVERT(date,'1996-06-07'), N'Action'),
 (N'National Treasure', CONVERT(date,'2004-11-19'), N'Action'),
 (N'National Treasure', CONVERT(date,'2004-11-19'), N'Comedy'),
 (N'Mandy',             CONVERT(date,'2018-09-14'), N'Horror')
) v(Title, ReleaseDate, GenreName)
JOIN dbo.Film f ON f.Title = v.Title AND f.ReleaseDate = v.ReleaseDate
JOIN dbo.Genre g ON g.GenreName = v.GenreName
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.FilmGenre fg
    WHERE fg.FilmID = f.FilmID AND fg.GenreID = g.GenreID
);
GO

/* Production companies (M:N) */
INSERT INTO dbo.FilmProductionCompany (FilmID, ProductionCompanyID)
SELECT f.FilmID, pc.ProductionCompanyID
FROM (VALUES
 (N'Face/Off',          CONVERT(date,'1997-06-27'), N'Touchstone Pictures'),
 (N'Con Air',           CONVERT(date,'1997-06-06'), N'Touchstone Pictures'),
 (N'The Rock',          CONVERT(date,'1996-06-07'), N'Jerry Bruckheimer Films'),
 (N'Mandy',             CONVERT(date,'2018-09-14'), N'Saturn Films'),
 (N'National Treasure', CONVERT(date,'2004-11-19'), N'Jerry Bruckheimer Films')
) v(Title, ReleaseDate, CompanyName)
JOIN dbo.Film f ON f.Title = v.Title AND f.ReleaseDate = v.ReleaseDate
JOIN dbo.ProductionCompany pc ON pc.CompanyName = v.CompanyName
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.FilmProductionCompany fpc
    WHERE fpc.FilmID = f.FilmID AND fpc.ProductionCompanyID = pc.ProductionCompanyID
);
GO

/* Credits: Nicolas Cage as lead actor in all 5 films */
INSERT INTO dbo.FilmCredit (FilmID, PersonID, RoleTypeID, ActingRoleClassID, CharacterName, BillingOrder)
SELECT f.FilmID, p.PersonID, rt.RoleTypeID, arc.ActingRoleClassID, v.CharacterName, 1
FROM (VALUES
 (N'Face/Off',          CONVERT(date,'1997-06-27'), N'Castor Troy / Sean Archer'),
 (N'Con Air',           CONVERT(date,'1997-06-06'), N'Cameron Poe'),
 (N'The Rock',          CONVERT(date,'1996-06-07'), N'Stanley Goodspeed'),
 (N'National Treasure', CONVERT(date,'2004-11-19'), N'Benjamin Franklin Gates'),
 (N'Mandy',             CONVERT(date,'2018-09-14'), N'Red Miller')
) v(Title, ReleaseDate, CharacterName)
JOIN dbo.Film f ON f.Title = v.Title AND f.ReleaseDate = v.ReleaseDate
JOIN dbo.Person p ON p.FullName = N'Nicolas Cage'
JOIN dbo.RoleType rt ON rt.RoleTypeName = N'Actor'
JOIN dbo.ActingRoleClass arc ON arc.RoleClassName = N'Lead'
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.FilmCredit fc
    WHERE fc.FilmID = f.FilmID AND fc.PersonID = p.PersonID AND fc.RoleTypeID = rt.RoleTypeID
);
GO

/* Credits: supporting cast */
INSERT INTO dbo.FilmCredit (FilmID, PersonID, RoleTypeID, ActingRoleClassID, CharacterName, BillingOrder)
SELECT f.FilmID, p.PersonID, rt.RoleTypeID, arc.ActingRoleClassID, v.CharacterName, v.BillingOrder
FROM (VALUES
 (N'Face/Off',          CONVERT(date,'1997-06-27'), N'John Travolta',  N'Sean Archer / Castor Troy', 2),
 (N'Con Air',           CONVERT(date,'1997-06-06'), N'John Malkovich', N'Cyrus "The Virus" Grissom', 2),
 (N'The Rock',          CONVERT(date,'1996-06-07'), N'Sean Connery',   N'John Mason', 2),
 (N'The Rock',          CONVERT(date,'1996-06-07'), N'Ed Harris',      N'Gen. Francis Hummel', 3),
 (N'National Treasure', CONVERT(date,'2004-11-19'), N'Diane Kruger',   N'Abigail Chase', 2),
 (N'Mandy',             CONVERT(date,'2018-09-14'), N'Pedro Pascal',   N'(supporting role)', 2)
) v(Title, ReleaseDate, PersonName, CharacterName, BillingOrder)
JOIN dbo.Film f ON f.Title = v.Title AND f.ReleaseDate = v.ReleaseDate
JOIN dbo.Person p ON p.FullName = v.PersonName
JOIN dbo.RoleType rt ON rt.RoleTypeName = N'Actor'
JOIN dbo.ActingRoleClass arc ON arc.RoleClassName = N'Supporting'
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.FilmCredit fc
    WHERE fc.FilmID = f.FilmID AND fc.PersonID = p.PersonID AND fc.RoleTypeID = rt.RoleTypeID
);
GO

/* Credits: directors (stored as FilmCredit rows with RoleType=Director) */
INSERT INTO dbo.FilmCredit (FilmID, PersonID, RoleTypeID)
SELECT f.FilmID, p.PersonID, rt.RoleTypeID
FROM (VALUES
 (N'Face/Off',          CONVERT(date,'1997-06-27'), N'Brian De Palma'),
 (N'Con Air',           CONVERT(date,'1997-06-06'), N'Simon West'),
 (N'The Rock',          CONVERT(date,'1996-06-07'), N'Michael Bay'),
 (N'Mandy',             CONVERT(date,'2018-09-14'), N'Panos Cosmatos')
) v(Title, ReleaseDate, DirectorName)
JOIN dbo.Film f ON f.Title = v.Title AND f.ReleaseDate = v.ReleaseDate
JOIN dbo.Person p ON p.FullName = v.DirectorName
JOIN dbo.RoleType rt ON rt.RoleTypeName = N'Director'
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.FilmCredit fc
    WHERE fc.FilmID = f.FilmID AND fc.PersonID = p.PersonID AND fc.RoleTypeID = rt.RoleTypeID
);
GO

/* Rage moments */
INSERT INTO dbo.RageMoment (FilmID, TimestampSeconds, Description)
SELECT f.FilmID, v.TimestampSeconds, v.Description
FROM (VALUES
 (N'Face/Off',          CONVERT(date,'1997-06-27'), 5400, N'Airport scream showdown'),
 (N'Con Air',           CONVERT(date,'1997-06-06'), 4200, N'Plane rage eruption'),
 (N'Mandy',             CONVERT(date,'2018-09-14'), 3600, N'Chainsaw vengeance'),
 (N'National Treasure', CONVERT(date,'2004-11-19'), 1800, N'Heated discovery scene')
) v(Title, ReleaseDate, TimestampSeconds, Description)
JOIN dbo.Film f ON f.Title = v.Title AND f.ReleaseDate = v.ReleaseDate
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.RageMoment rm
    WHERE rm.FilmID = f.FilmID AND rm.TimestampSeconds = v.TimestampSeconds
);
GO

/* Financials (optional) */
INSERT INTO dbo.FilmFinancials (FilmID, BudgetUSD, TotalBoxOfficeUSD, CommercialOutcome)
SELECT f.FilmID, v.BudgetUSD, v.BoxOfficeUSD, v.Outcome
FROM (VALUES
 (N'Face/Off',          CONVERT(date,'1997-06-27'), 80000000, 245000000, N'Success'),
 (N'Con Air',           CONVERT(date,'1997-06-06'), 75000000, 224000000, N'Success'),
 (N'The Rock',          CONVERT(date,'1996-06-07'), 75000000, 335000000, N'Success'),
 (N'National Treasure', CONVERT(date,'2004-11-19'), 100000000, 347000000, N'Success'),
 (N'Mandy',             CONVERT(date,'2018-09-14'), 6000000, 14000000, N'Moderate')
) v(Title, ReleaseDate, BudgetUSD, BoxOfficeUSD, Outcome)
JOIN dbo.Film f ON f.Title = v.Title AND f.ReleaseDate = v.ReleaseDate
WHERE NOT EXISTS (SELECT 1 FROM dbo.FilmFinancials ff WHERE ff.FilmID = f.FilmID);
GO

------------------------------------------------------------
-- VERIFY (evidence migration worked)
------------------------------------------------------------

SELECT Title, ReleaseDate, RuntimeMinutes, MPAARating
FROM dbo.Film
WHERE (Title = N'Face/Off'            AND ReleaseDate = CONVERT(date,'1997-06-27'))
   OR (Title = N'Con Air'             AND ReleaseDate = CONVERT(date,'1997-06-06'))
   OR (Title = N'The Rock'            AND ReleaseDate = CONVERT(date,'1996-06-07'))
   OR (Title = N'National Treasure'   AND ReleaseDate = CONVERT(date,'2004-11-19'))
   OR (Title = N'Mandy'               AND ReleaseDate = CONVERT(date,'2018-09-14'))
ORDER BY ReleaseDate;
GO

SELECT TOP 50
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
WHERE f.Title IN (N'Face/Off', N'Con Air', N'The Rock', N'National Treasure', N'Mandy')
ORDER BY f.Title, rt.RoleTypeName, fc.BillingOrder;
GO

SELECT f.Title, rm.TimestampSeconds, rm.Description
FROM dbo.RageMoment rm
JOIN dbo.Film f ON f.FilmID = rm.FilmID
WHERE f.Title IN (N'Face/Off', N'Con Air', N'National Treasure', N'Mandy')
ORDER BY f.Title, rm.TimestampSeconds;
GO
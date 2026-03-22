-- Before Adding Leaving Las Vegas
USE NicMDB
GO

SELECT * FROM FilmAward


-- Insert new data

EXEC dbo.sp_UpsertFilm
    @Title = N'Leaving Las Vegas',
    @ReleaseDate = '1995-10-27',
    @Description = N'A suicidal alcoholic forms a relationship with a Las Vegas sex worker while spiraling toward self-destruction.',
    @CageRageDescription = N'Raw emotional collapse',
    @DefiningCharacteristic = N'Devastating vulnerability';
GO

EXEC dbo.sp_AddFilmPersonRole
    @FilmTitle = N'Leaving Las Vegas',
    @FilmReleaseDate = '1995-10-27',
    @PersonFullName = N'Nicolas Cage',
    @RoleTypeName = N'Actor',
    @ActingRoleClassName = N'Lead',
    @CharacterName = N'Ben Sanderson',
    @BillingOrder = 1;
GO

EXEC dbo.sp_AddFilmPersonRole
    @FilmTitle = N'Leaving Las Vegas',
    @FilmReleaseDate = '1995-10-27',
    @PersonFullName = N'Elisabeth Shue',
    @RoleTypeName = N'Actor',
    @ActingRoleClassName = N'Lead',
    @CharacterName = N'Sera',
    @BillingOrder = 2;
GO

EXEC dbo.sp_AddFilmPersonRole
    @FilmTitle = N'Leaving Las Vegas',
    @FilmReleaseDate = '1995-10-27',
    @PersonFullName = N'Mike Figgis',
    @RoleTypeName = N'Director';
GO

EXEC dbo.sp_AddFilmGenre
    @FilmTitle = N'Leaving Las Vegas',
    @FilmReleaseDate = '1995-10-27',
    @GenreName = N'Drama';
GO

EXEC dbo.sp_AddFilmFinancials
    @FilmTitle = N'Leaving Las Vegas',
    @FilmReleaseDate = '1995-10-27',
    @BudgetUSD = 4000000,
    @TotalBoxOfficeUSD = 49800000,
    @CommercialOutcome = N'Success';
GO

EXEC dbo.sp_AddFilmAward
    @FilmTitle = N'Leaving Las Vegas',
    @FilmReleaseDate = '1995-10-27',
    @AwardTypeName = N'Academy Awards',
    @ResultName = N'Win',
    @Category = N'Best Actor',
    @AwardYear = 1996,
    @Notes = N'Nicolas Cage';
GO



-- After Adding Leaving Las Vegas
SELECT * FROM FilmAward


--- Columns in Film

USE NicMDB
GO

SELECT * FROM Film




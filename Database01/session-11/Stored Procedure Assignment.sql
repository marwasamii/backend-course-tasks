USE StackOverflow2010;

--QUESTION 1
GO
CREATE OR ALTER PROCEDURE sp_GetRecentBadges @DaysBack INT
AS
	BEGIN
	SET NOCOUNT ON;
		SELECT Id, Name, UserId, Date
		FROM Badges
		WHERE DATE >= DATEADD(DAY,-@DaysBack,GETDATE());
	END;
GO
EXEC dbo.sp_GetRecentBadges @DaysBack = 6000;

--QUESTION 2
GO
CREATE OR ALTER PROCEDURE sp_GetUserSummary @UserId INT, 
@TotalPosts INT OUTPUT, @TotalBadges INT OUTPUT, @AvgPosts DECIMAL(10,2) OUTPUT
AS
BEGIN
	SELECT @TotalPosts = COUNT(*) 
	FROM Posts WHERE OwnerUserId = @UserId;
	SELECT @TotalBadges = COUNT(*)
	FROM Badges WHERE UserId = @UserId;
	SELECT @AvgPosts = AVG(CAST(SCORE AS DECIMAL(10,2)))
	FROM Posts WHERE OwnerUserId = @UserId;

END
GO

DECLARE @Posts INT, @Badges INT, @AvgPosts DECIMAL(10,2);
EXEC sp_GetUserSummary @UserId = 1, @TotalPosts = @Posts OUTPUT, @TotalBadges = @Badges OUTPUT, @AvgPosts = @AvgPosts OUTPUT;
SELECT @Posts , @Badges , @AvgPosts;
--QUESTION 3
GO
CREATE OR ALTER PROCEDURE sp_SearchPosts @Keyword VARCHAR(100), @MinScore INT = 0
AS
BEGIN
	SELECT Id,Title,Score
	FROM Posts
	WHERE Title LIKE '%' + @Keyword + '%' AND Score >= @MinScore
	ORDER BY Score DESC;
END
GO
EXEC sp_SearchPosts @Keyword = 'SQL' , @MinScore = 100;
EXEC sp_SearchPosts @Keyword = 'database';
--QUESTION 4
GO
CREATE OR ALTER PROCEDURE sp_AnalyzeUserActivity @UserId INT,  @ActivityScore INT OUTPUT
AS 
BEGIN
	-- ActivityScore = Reputation + (Number of Posts × 10)
	DECLARE @TotalPosts INT = 0;
	DECLARE @Reputation INT = 0;

	SELECT @TotalPosts = COUNT(*)
	FROM Posts
	WHERE OwnerUserId = @UserId;

	SELECT @Reputation = COALESCE(Reputation,0)
	FROM Users
	WHERE Id = @UserId;

	SET @ActivityScore = @Reputation + (@TotalPosts * 10);

	SELECT TOP 5
		Id,
		Title,
		Score,
		ViewCount,
		CreationDate
	FROM Posts
	WHERE OwnerUserId = @UserId
	ORDER BY Score DESC;

END
GO

DECLARE @Score INT;
EXEC sp_AnalyzeUserActivity @UserId = 1, @ActivityScore = @Score OUTPUT;
SELECT @Score AS ActivityScore;
--QUESTION 5
GO
CREATE OR ALTER PROCEDURE sp_GetReputationInOut @UserIdOrReputation INT OUTPUT
AS
BEGIN 
	DECLARE @Reputation INT;
	SELECT @Reputation = Reputation
	FROM Users
	WHERE Id = @UserIdOrReputation;

	SET @UserIdOrReputation = @Reputation;
END
GO

DECLARE @VAL INT = 1;
EXEC sp_GetReputationInOut @UserIdOrReputation = @VAL OUTPUT;
SELECT @VAL AS Reputation;
--QUESTION 6
GO
CREATE OR ALTER PROCEDURE sp_UpdatePostScore @PostId INT, @NewScore INT
AS
BEGIN
	BEGIN TRY
		BEGIN TRANSACTION
		IF NOT EXISTS(SELECT 1 FROM Posts WHERE Id = @PostId)
		BEGIN 
			RAISERROR('The Post with id : %d Not exist',16,1,@PostId) WITH LOG;
			RETURN
		END

		UPDATE Posts
		SET Score = @NewScore
		WHERE Id = @PostId;
		PRINT('Score of the post updated successfully');
		COMMIT TRANSACTION;
	END TRY

	BEGIN CATCH
		IF @@TRANCOUNT > 0
			ROLLBACK TRANSACTION;
		SELECT 'ERROR : ' + ERROR_MESSAGE() AS RESULT;
	END CATCH
END;
GO

EXEC dbo.sp_UpdatePostScore @PostId = 4, @NewScore = 50;
EXEC dbo.sp_UpdatePostScore @PostId = -999, @NewScore = 10;
GO
--QUESTION 7
GO
CREATE OR ALTER PROCEDURE sp_GetTopUsersByReputation @Top INT, @MinimumValue INT
AS
BEGIN 
	SELECT TOP(@Top)
		Id,
		DisplayName,
		Reputation,
		Location
		FROM Users
	WHERE Reputation > @MinimumValue
	ORDER BY Reputation DESC;
END
GO

CREATE TABLE TopUsersArchive(
	Id INT,
	UserName VARCHAR(100),
	Reputation INT,
	Location NVARCHAR(100),
	CreatedDate DATE DEFAULT GETDATE()
);

INSERT INTO TopUsersArchive(Id,UserName,Reputation,Location)
EXEC sp_GetTopUsersByReputation @Top = 10, @MinimumValue = 50000;

SELECT * FROM TopUsersArchive;
--QUESTION 8
 CREATE TABLE UserLog (
        LogId INT IDENTITY(1,1) PRIMARY KEY,
        UserId INT,
        Action VARCHAR(100),
        Details VARCHAR(MAX),
        CreatedAt DATE DEFAULT GETDATE()
    );

GO
CREATE OR ALTER PROC sp_InsertUserLog @UserId INT,@Action VARCHAR(100),@Details VARCHAR(MAX),@LogId INT OUTPUT
AS 
BEGIN 
	BEGIN TRY 
		BEGIN TRANSACTION 
		INSERT INTO UserLog(UserId,Action,Details)
		VALUES (@UserId,@Action,@Details);
		SET @LogId = SCOPE_IDENTITY();
		COMMIT TRANSACTION;
	END TRY 
	BEGIN CATCH 
		IF @@TRANCOUNT > 0
			ROLLBACK;

	END CATCH;
END
GO

DECLARE @NewLogId INT;

EXEC sp_InsertUserLog
    @UserId = 1,
    @Action = 'Login',
    @Details = 'Successful login from web client',
    @LogId = @NewLogId OUTPUT;

SELECT @NewLogId AS InsertedLogId;

SELECT *
FROM UserLog
WHERE LogId = @NewLogId;
--QUESTION 9
GO
CREATE OR ALTER PROCEDURE sp_UpdateUserReputation @UserId INT, @NewReputation INT, @RowsAffected INT OUTPUT
AS
BEGIN
	SET @RowsAffected = 0;

	 IF @NewReputation < 0
    BEGIN
        RAISERROR('Reputation value cannot be negative (%d).', 16, 1, @NewReputation);
        RETURN -1;
    END;
	IF NOT EXISTS (SELECT 1 FROM dbo.Users WHERE Id = @UserId)
    BEGIN
        RAISERROR('User with Id %d does not exist.', 16, 1, @UserId);
        RETURN -1;
    END;

	BEGIN TRY 
		BEGIN TRANSACTION;
			UPDATE Users
			SET Reputation = @NewReputation
			WHERE Id = @UserId;

			SET @RowsAffected = @@ROWCOUNT;
		COMMIT TRANSACTION;
	END TRY
	BEGIN CATCH
		IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        SET @RowsAffected = 0;
        THROW;
	END CATCH
END
GO

DECLARE @Rows INT;
DECLARE @Status INT;

EXEC @Status = sp_UpdateUserReputation
    @UserId = 1,
    @NewReputation = 1500,
    @RowsAffected = @Rows OUTPUT;

SELECT @Status AS ReturnCode, @Rows AS RowsAffected;
--QUESTION 10
GO
CREATE OR ALTER PROC sp_DeleteLowScorePosts @Value INT, @DeletedRecNum INT OUTPUT
AS
BEGIN
	SET @DeletedRecNum = 0;
	BEGIN TRY
		BEGIN TRANSACTION 
			DELETE FROM Posts
			WHERE Score <= @Value;
			SET @DeletedRecNum = @@ROWCOUNT;
		COMMIT TRANSACTION;
		RETURN 0;
	END TRY
	BEGIN CATCH 
		IF @@TRANCOUNT > 0
			ROLLBACK TRANSACTION;
		
		SET @DeletedRecNum = 0;

		THROW;
	END CATCH
END
GO

SELECT COUNT(*) AS CandidateCount
FROM dbo.Posts
WHERE Score <= -5;

DECLARE @Deleted INT;
DECLARE @Status INT;

EXEC @Status = sp_DeleteLowScorePosts
    @Value = 5,
    @DeletedRecNum = @Deleted OUTPUT;

SELECT @Status AS ReturnCode, @Deleted AS DeletedCount;
--QUESTION 11
GO
CREATE OR ALTER PROC sp_BulkInsertBadges
	@UserId INT,
    @BadgeCount INT,
    @BadgeName NVARCHAR(40) = N'Contributor',
    @InsertedCount INT = 0 OUTPUT
AS
BEGIN
SET NOCOUNT ON;
    SET @InsertedCount = 0;

    IF @BadgeCount IS NULL OR @BadgeCount <= 0
    BEGIN
        RAISERROR('BadgeCount must be a positive integer.', 16, 1);
        RETURN -1;
    END;

    IF NOT EXISTS (SELECT 1 FROM dbo.Users WHERE Id = @UserId)
    BEGIN
        RAISERROR('User with Id %d does not exist.', 16, 1, @UserId);
        RETURN -1;
    END;

    BEGIN TRY
        BEGIN TRANSACTION;

            INSERT INTO dbo.Badges (UserId, Name, Date)
            SELECT TOP (@BadgeCount)
                @UserId,
                CONCAT(@BadgeName, N' #', ROW_NUMBER() OVER (ORDER BY (SELECT NULL))),
                SYSDATETIME()
            FROM sys.all_objects AS a
            CROSS JOIN sys.all_objects AS b;

            SET @InsertedCount = @@ROWCOUNT;

        COMMIT TRANSACTION;
        RETURN 0;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;

        SET @InsertedCount = 0;
        THROW;
    END CATCH;
END
GO
DECLARE @Inserted INT;
DECLARE @Status INT;

EXEC @Status = dbo.sp_BulkInsertBadges
    @UserId = 1,
    @BadgeCount = 5,
    @BadgeName = N'Reviewer',
    @InsertedCount = @Inserted OUTPUT;

SELECT @Status AS ReturnCode, @Inserted AS InsertedCount;

SELECT TOP (5) *
FROM dbo.Badges
WHERE UserId = 1
ORDER BY Id DESC;
GO
--QUESTION 12
CREATE OR ALTER PROCEDURE dbo.sp_GetUserStats
    @UserId INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        @UserId AS UserId,
        ISNULL((SELECT COUNT(*) FROM dbo.Posts WHERE OwnerUserId = @UserId), 0) AS TotalPosts,
        ISNULL((SELECT SUM(CAST(Score AS BIGINT)) FROM dbo.Posts WHERE OwnerUserId = @UserId), 0) AS TotalScore,
        ISNULL((SELECT COUNT(*) FROM dbo.Badges WHERE UserId = @UserId), 0) AS TotalBadges;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_GenerateUserReport
    @UserId INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.Users WHERE Id = @UserId)
    BEGIN
        RAISERROR('User with Id %d does not exist.', 16, 1, @UserId);
        RETURN -1;
    END;

    DECLARE @Stats TABLE (
        UserId INT PRIMARY KEY,
        TotalPosts INT NOT NULL,
        TotalScore BIGINT NOT NULL,
        TotalBadges INT NOT NULL
    );

    BEGIN TRY
        INSERT INTO @Stats (UserId, TotalPosts, TotalScore, TotalBadges)
        EXEC dbo.sp_GetUserStats @UserId = @UserId;

        SELECT
            u.Id AS UserId,
            u.DisplayName,
            ISNULL(u.Location, N'Not specified') AS Location,
            u.Reputation,
            s.TotalPosts,
            s.TotalScore,
            s.TotalBadges,
            CASE
                WHEN u.Reputation >= 100000 OR s.TotalBadges >= 100 THEN N'Legend'
                WHEN u.Reputation >= 25000  OR s.TotalBadges >= 25  THEN N'Veteran'
                WHEN u.Reputation >= 1000   OR s.TotalPosts >= 10    THEN N'Contributor'
                ELSE N'Newcomer'
            END AS UserLevel,
            CONCAT(
                u.DisplayName,
                N' (',
                CASE
                    WHEN u.Reputation >= 100000 OR s.TotalBadges >= 100 THEN N'Legend'
                    WHEN u.Reputation >= 25000  OR s.TotalBadges >= 25  THEN N'Veteran'
                    WHEN u.Reputation >= 1000   OR s.TotalPosts >= 10    THEN N'Contributor'
                    ELSE N'Newcomer'
                END,
                N') - Reputation: ', u.Reputation,
                N', Posts: ', s.TotalPosts,
                N', Badges: ', s.TotalBadges
            ) AS FormattedSummary
        FROM dbo.Users AS u
        INNER JOIN @Stats AS s
            ON s.UserId = u.Id;

        RETURN 0;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH;
END;
GO

EXEC dbo.sp_GenerateUserReport @UserId = 1;
GO



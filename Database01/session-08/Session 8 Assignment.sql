USE StackOverflow2010;

-- Question 01
SELECT Id,DisplayName,Reputation
FROM Users
WHERE Reputation > 8000
UNION 
SELECT U.Id,U.DisplayName,U.Reputation
FROM Users U INNER JOIN Posts P
ON U.Id = P.OwnerUserId
GROUP BY U.Id,U.DisplayName,U.Reputation
HAVING COUNT(P.Id) > 15;
-- Question 02
SELECT Id,DisplayName,Reputation
FROM Users
WHERE Reputation > 3000
INTERSECT
SELECT U.Id,U.DisplayName,U.Reputation
FROM Users U INNER JOIN Badges B
ON U.Id = B.UserId
GROUP BY U.Id,U.DisplayName,U.Reputation
HAVING COUNT(B.Id) >= 5;
-- Question 03
SELECT Id,Title,Score
FROM Posts
WHERE Score > 20
EXCEPT
SELECT P.Id,P.Title,P.Score
FROM Posts P INNER JOIN Comments C
ON P.Id = C.PostId
GROUP BY P.Id,P.Title,P.Score
HAVING COUNT(C.Id) > 0;
-- Question 04
SELECT Id,Title,Score,ViewCount,CreationDate,OwnerUserId
INTO Posts_Backup
FROM Posts
WHERE Score > 10;
-- Question 05
SELECT U.Id AS UserId, U.DisplayName,U.Reputation,U.Location,COUNT(P.Id) AS PostCount
INTO ActiveUsers 
FROM Users U JOIN Posts P
ON U.Id = P.OwnerUserId
WHERE U.Reputation > 1000
GROUP BY U.Id, U.DisplayName,U.Reputation,U.Location
HAVING COUNT(P.Id) >= 1 ;
-- Question 06
SELECT *
INTO Comments_Template 
FROM Comments
WHERE 1 = 0;
-- Question 07
SELECT 
	P.Id AS PostId,
	P.Title,
	U.DisplayName AS AuthorName,
	P.Score,
	P.ViewCount,
	COUNT(C.Id) AS CommentCount,
	SUM(C.Score) AS TotalCommentScore
INTO PostEngagementSummary 
FROM Posts P JOIN Users U
ON U.Id = P.OwnerUserId
JOIN Comments C 
ON P.Id = C.PostId
GROUP BY P.Id, P.Title, U.DisplayName, P.Score, P.ViewCount
HAVING COUNT(C.Id) >= 3;
-- Question 08
GO
CREATE OR ALTER FUNCTION dbo.CalculateAgeInDays(@CreationDate DATETIME)
RETURNS INT
AS 
BEGIN
	DECLARE @Age INT
	SET @Age = DATEDIFF(DAY,@CreationDate,GETDATE());
	RETURN @Age;
END;
GO

SELECT
	Id,
	Title,
	Score,
	dbo.CalculateAgeInDays(CreationDate) AS CalculatedAge
FROM Posts;
-- Question 09
GO
CREATE OR ALTER FUNCTION dbo.AssignBadgeLevel(@Reputation INT, @PostCount INT)
RETURNS VARCHAR(20)
AS
BEGIN
	DECLARE @Level Varchar(20)
	IF @Reputation > 10000 AND @PostCount > 50
		SET @Level = 'Gold'
	ELSE IF @Reputation > 5000 AND @PostCount > 20
		SET @Level = 'Silver'
	ELSE IF @Reputation > 1000 AND @PostCount > 5
		SET @Level = 'Bronze' 
	ELSE 
		SET @Level = 'None' 
	RETURN @Level
END;
GO

SELECT dbo.AssignBadgeLevel(10000,50);
-- Question 10
GO
CREATE OR ALTER FUNCTION dbo.PostsWithDays(@DaysBack INT)
RETURNS TABLE
AS 
	RETURN(
		SELECT 
			Id AS PostId,
			Title,
			Score,
			ViewCount,
			CreationDate
		FROM Posts
		WHERE CreationDate >= DATEADD(DAY, -@DaysBack, GETDATE())
	);
GO

SELECT PostId, Title, Score, ViewCount, CreationDate
FROM dbo.PostsWithDays(30);
SELECT PostId, Title, Score, ViewCount, CreationDate
FROM dbo.PostsWithDays(90);
-- Question 11
GO
CREATE OR ALTER FUNCTION dbo.TopUsersFromLocation(@MinReputation INT, @Location VARCHAR(100))
RETURNS TABLE
AS
	RETURN(
		SELECT
			Id AS UserId,
			DisplayName,
			Reputation,
			Location,
			CreationDate
		FROM Users
		WHERE Reputation >= @MinReputation AND
		(@Location IS NULL OR Location = @Location)
	);
GO

SELECT UserId, DisplayName, Reputation, Location, CreationDate
FROM dbo.TopUsersFromLocation(5000, NULL);

SELECT UserId, DisplayName, Reputation, Location, CreationDate
FROM dbo.TopUsersFromLocation(2000, 'Germany');
-- Question 12
WITH RankedPosts AS(
	SELECT 
		PostTypeId,
		Title,
		Score,
		ROW_NUMBER() OVER(PARTITION BY PostTypeId ORDER BY Score desc) AS PostRank
	FROM Posts
)SELECT 
	PostTypeId,
    Title,
    Score,
    PostRank
FROM RankedPosts
WHERE PostRank <= 3
ORDER BY PostTypeId, PostRank;
-- Question 13
WITH AvgReputationCTE AS(
	SELECT AVG(Reputation) AS AvgReputation
	FROM Users
)
SELECT 
	U.DisplayName,
	U.Reputation,
	A.AvgReputation
FROM Users U CROSS JOIN AvgReputationCTE A
WHERE U.Reputation > A.AvgReputation
ORDER BY U.Reputation DESC;
-- Question 14
WITH UserPostStats AS(
	SELECT 
		OwnerUserId,
		COUNT(Id) AS TotalPosts,
		AVG(Score) AS AverageScore
	FROM Posts
	WHERE OwnerUserId IS NOT NULL
	GROUP BY OwnerUserId
	HAVING COUNT(Id) > 5
)
SELECT
	U.DisplayName,
	U.Reputation,
	A.TotalPosts,
	A.AverageScore

FROM Users U JOIN UserPostStats A
ON U.Id = A.OwnerUserId;

-- Question 15
WITH PostCounts AS(
	SELECT
		OwnerUserId,
		COUNT(Id) AS PostCount
	FROM Posts
	GROUP BY OwnerUserId
),BadgeCounts AS(
	SELECT
		UserId,
		COUNT(Id) AS BadgeCount
	FROM Badges
	GROUP BY UserId
)
SELECT
	U.DisplayName,
	U.Reputation,
	COALESCE(P.PostCount, 0) AS PostCount,
    COALESCE(B.BadgeCount, 0) AS BadgeCount
FROM USERS U 
LEFT JOIN PostCounts P
ON U.Id = P.OwnerUserId
LEFT JOIN BadgeCounts B
ON U.Id = B.UserId;
-- Question 16
WITH NumberSequence AS(
	SELECT 1 AS Number
	UNION ALL
	SELECT Number + 1
	FROM NumberSequence
	WHERE Number < 20
)SELECT Number FROM NumberSequence;
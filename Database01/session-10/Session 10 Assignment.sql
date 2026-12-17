Use StackOverflow2010;

--Question 01
Go
Create Or Alter View vw_BasicUserInfo
As 
	Select 
		DisplayName,
		Reputation,
		Location,
		CreationDate
	From Users
Go

Select * From vw_BasicUserInfo;
--Question 02
Go
Create Or Alter View vw_HighScoringPosts
As
	Select 
		Title,
		Score,
		ViewCount,
		CreationDate
	From Posts
	Where Score > 10;
Go

Select * From vw_HighScoringPosts;

--Question 03
Go
Create Or Alter View vw_PostsWithAuthors(PostTitle, PostScore, AuthorName, AuthorReputation)
As
	Select 
		P.Title,
		P.Score,
		U.DisplayName,
		U.Reputation
	From Posts P Join Users U
	On P.OwnerUserId = U.Id
Go

Select * From vw_PostsWithAuthors;
--Question 04
Go
Create Or Alter View vw_PostCommentStats(PostId, TotalCommentCount, TotalCommentScores, AverageScore)
AS
	Select 
		PostId,
		COUNT(*),
		SUM(Score),
		AVG(Score)
	From Comments
	GROUP BY PostId;
Go

Select * From vw_PostCommentStats;
--Question 05
Go
Create Or Alter View dbo.vw_UserActivityIndexed(UserId, DisplayName, Reputation, TotalPostsCount)
WITH SCHEMABINDING
As
Select 
	U.Id,
	U.DisplayName,
	U.Reputation,
	COUNT_BIG(*)
From dbo.Users U Inner Join dbo.Posts P
On  P.OwnerUserId = U.Id
Group By U.Id,
	     U.DisplayName,
	     U.Reputation
Go

Create Unique Clustered Index IX_vw_UserActivityIndexed_UserId
On dbo.vw_UserActivityIndexed(UserId);
Go
--Question 06
Select *
Into HighRep
From Users
Where Reputation > 5000;
Select *
Into LowRep
From Users
Where Reputation <= 5000;
Go
Create Or Alter View vw_UsersPartitioned
As
	Select * From HighRep
	Union All
	Select * From LowRep
Go

Select * From vw_UsersPartitioned;
--Question 07
Go
Create Or Alter View vw_EditableUsers(UserId, DisplayName, Location)
As
	Select
		Id,
		DisplayName,
		Location
	From Users
Go

SELECT UserId, DisplayName, Location
FROM dbo.vw_EditableUsers
WHERE UserId = 1;

UPDATE dbo.vw_EditableUsers
SET Location = N'Sadat City, Egypt'
WHERE UserId = 1;

SELECT UserId, DisplayName, Location
FROM dbo.vw_EditableUsers
WHERE UserId = 1;
GO
--Question 08
Go
Create Or Alter View vw_QualityPosts
As 
	Select
		Id As PostId,
		Title,
		Score,
		ViewCount
	From Posts
	Where Score >= 20
	With Check Option
Go

SELECT * FROM dbo.vw_QualityPosts WHERE PostId = 9;

UPDATE dbo.vw_QualityPosts
SET Score = 25
WHERE PostId = 9;

UPDATE dbo.vw_QualityPosts
SET Score = 15
WHERE PostId = 9;
--Question 09
GO
CREATE OR ALTER VIEW dbo.vw_ComprehensivePostInfo (
    PostId,
    Title,
    Score,
    AuthorName,
    AuthorReputation,
    CommentCount
)
AS
    SELECT
        P.Id,
        P.Title,
        P.Score,
        U.DisplayName,
        U.Reputation,
        COUNT(C.Id)
    FROM dbo.Posts AS P
    LEFT JOIN dbo.Users AS U
        ON P.OwnerUserId = U.Id
    LEFT JOIN dbo.Comments AS C
        ON C.PostId = P.Id
    GROUP BY
        P.Id,
        P.Title,
        P.Score,
        U.DisplayName,
        U.Reputation;
GO

SELECT TOP 20 *
FROM dbo.vw_ComprehensivePostInfo
ORDER BY CommentCount DESC;
GO
--Question 10
GO
CREATE OR ALTER VIEW dbo.vw_UserBadgeStats (
    UserId,
    DisplayName,
    Reputation,
    TotalBadgeCount,
    UniqueBadgeNames
)
AS
    SELECT
        U.Id,
        U.DisplayName,
        U.Reputation,
        COUNT(B.Id),
        STRING_AGG(CAST(B.Name AS NVARCHAR(MAX)), ', ')
    FROM dbo.Users AS U
    LEFT JOIN dbo.Badges AS B
        ON B.UserId = U.Id
    GROUP BY
        U.Id,
        U.DisplayName,
        U.Reputation;
GO

SELECT TOP 20 *
FROM dbo.vw_UserBadgeStats
ORDER BY TotalBadgeCount DESC;
GO

--Question 11
GO
CREATE OR ALTER VIEW dbo.vw_ActiveUsers (
    UserId,
    DisplayName,
    Reputation,
    LastActivityDate
)
AS
    SELECT
        U.Id,
        U.DisplayName,
        U.Reputation,
        MAX(P.CreationDate)
    FROM dbo.Users AS U
    LEFT JOIN dbo.Posts AS P
        ON P.OwnerUserId = U.Id
    GROUP BY
        U.Id,
        U.DisplayName,
        U.Reputation
    HAVING
        MAX(P.CreationDate) >= DATEADD(DAY, -365, GETDATE())
        OR U.Reputation > 1000;
GO

SELECT TOP 20 *
FROM dbo.vw_ActiveUsers
ORDER BY Reputation DESC;
GO


--Question 12
CREATE OR ALTER VIEW dbo.vw_UserPostMetrics (
    UserId,
    TotalPosts,
    TotalViews,
    TotalScore
)
WITH SCHEMABINDING
AS
    SELECT
        P.OwnerUserId AS UserId,
        COUNT_BIG(*) AS TotalPosts,
        SUM(CAST(ISNULL(P.ViewCount, 0) AS BIGINT)) AS TotalViews,
        SUM(CAST(ISNULL(P.Score, 0) AS BIGINT)) AS TotalScore
    FROM dbo.Posts AS P
    WHERE P.OwnerUserId IS NOT NULL
    GROUP BY
        P.OwnerUserId;
GO

CREATE UNIQUE CLUSTERED INDEX IX_vw_UserPostMetrics_UserId
ON dbo.vw_UserPostMetrics (UserId);
GO

SELECT TOP 20
    UserId,
    TotalPosts,
    TotalViews,
    CAST(TotalScore AS FLOAT) / NULLIF(TotalPosts, 0) AS AvgScore
FROM dbo.vw_UserPostMetrics WITH (NOEXPAND)
ORDER BY TotalViews DESC;
GO
--Question 13
Go
Create Or Alter View vw_PostsByCategory (PostId , PostTitle , PostScore,Category)
As
   Select p.Id , p.Title, p.Score ,
    CASE 
        WHEN p.Score >= 100 THEN 'Excellent'
        WHEN p.Score >= 50 AND P.Score <=99 THEN 'Good'
        WHEN p.Score >= 10 AND P.Score <=49 THEN 'Average'
         WHEN p.Score < 10 THEN 'Low'
    END 
FROM Posts p
WHERE p.Title IS NOT NULL;
GO

SELECT * 
FROM vw_PostsByCategory 
WHERE Category = 'Excellent';
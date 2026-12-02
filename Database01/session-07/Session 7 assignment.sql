use StackOverflow2010;

-- Question 01
SELECT 
	UPPER(DisplayName) AS UpperDisplayName,
	LEN(DisplayName) AS NameLength
FROM Users;

-- Question 02 
SELECT 
	Title,
	DATEDIFF(DAY,CreationDate, GETDATE()) AS DaysSinceCreation
FROM Posts;

-- Question 03 
SELECT
	OwnerUserId ,
	COUNT(*) AS PostCount
FROM Posts
WHERE OwnerUserId IS NOT NULL
GROUP BY OwnerUserId;

-- Question 04
SELECT 
	DisplayName,
	Reputation
FROM Users
WHERE Reputation > 
(SELECT AVG(Reputation) FROM Users);

-- Question 05
SELECT
	Title,
	SUBSTRING(ISNULL(Title, 'No Title'),1,50) AS ShortTitle
FROM Posts;

-- Question 06 
SELECT 
	PostTypeId,
	SUM(Score) AS TotalScore,
	AVG(Score) AS AverageScore,
	COUNT(*) AS PostCount
FROM Posts
GROUP BY PostTypeId
HAVING COUNT(*) > 100;

-- Question 07 
SELECT 
	DisplayName,
	(SELECT COUNT(*) FROM Badges B WHERE U.Id = B.UserId) AS BadgeCount
FROM Users U;

-- Question 08 
SELECT
	Title,
	Score,
	FORMAT(CreationDate, 'MMM dd, yyyy') AS CreationDate
FROM Posts
WHERE CHARINDEX('SQL',Title) != 0;

-- Question 09
SELECT 
	PostId,
	COUNT(*) AS TotalComments,
	SUM(Score) AS TotalScore,
	AVG(Score) AS AverageScore
FROM Comments
GROUP BY PostId
HAVING COUNT(*) > 5;

-- Question 10
SELECT 
	DisplayName,
	Location,
	IIF(Reputation > 5000,'High','Normal') AS ReputationLevel
FROM Users
WHERE Location IS NOT NULL;

-- Question 11
SELECT 
	U.DisplayName,
    P.TotalPosts,
    P.AverageScore
FROM Users U JOIN 
(SELECT 
	OwnerUserId,
	COUNT(*) AS TotalPosts,
	AVG(Score) AS AverageScore
FROM Posts
WHERE OwnerUserId IS NOT NULL
GROUP BY OwnerUserId
HAVING COUNT(*) > 3) P
ON U.Id = P.OwnerUserId;

-- Question 12
SELECT
	UserId,
	Name,
	COUNT(*) AS BadgeCount
FROM Badges
GROUP BY UserId,Name 
HAVING COUNT(*) > 1;

-- Question 13
SELECT 
	Id,
	DisplayName,
	ROUND(CAST(DATEDIFF(YEAR, CreationDate, GETDATE()) AS DECIMAL(10, 2)), 2) AS AccountAgeYears,
	ABS(DownVotes) AS AbsDownVotes
FROM Users;

-- Question 14
SELECT
	P.Title,
	COALESCE(U.DisplayName, 'Anonymous') AS AuthorName,
	U.Reputation AS AuthorReputation,
	C.CommentCount,
	C.TotalScore
FROM Posts P JOIN
(SELECT PostId,COUNT(*) AS CommentCount, SUM(Score) AS TotalScore FROM Comments GROUP BY PostId HAVING COUNT(*) > 3) C 
ON P.Id = C.PostId
LEFT JOIN Users U
ON P.OwnerUserId = U.Id
WHERE P.Score > 10;






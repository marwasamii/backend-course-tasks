use StackOverflow2010;

--Question 01 
SELECT TOP 15 DisplayName, Reputation, Location
FROM Users
ORDER BY Reputation DESC;

--Question 02
SELECT TOP 10 WITH TIES Title, Score, ViewCount
FROM Posts
ORDER BY Score DESC;

--Question 03
SELECT DisplayName, Reputation
FROM Users
ORDER BY Reputation DESC
OFFSET 20 ROWS
FETCH NEXT 10 ROWS ONLY;

--Question 04
SELECT 
	ROW_NUMBER() OVER(ORDER BY Score DESC) AS ROWNUMBER,
	Title,
	Score
FROM Posts
WHERE Title IS NOT NULL;

--Question 05 
SELECT
	RANK() OVER(ORDER BY Reputation DESC) AS [RANK],
	DisplayName,
	Reputation
FROM Users;

-- Users eith the same reputation value will take the same rank.
-- Next distinct rank skips numbers according to the total number of rows processed up to that point, reflecting each row's true position in the ordered set.

--Question 06
SELECT 
	DENSE_RANK() OVER(ORDER BY Score DESC) AS DENSERANK,
	Title,
	Score
FROM Posts;

--No gaps vs. gaps after ties: DENSE_RANK() assigns consecutive numbers without skipping ranks after tied values, whereas RANK() skips numbers based on the count of tied rows.
--Tied rows: Both functions give the same rank to rows with equal values in the ORDER BY expression.

--Question 07 
SELECT
	NTILE(5) OVER(ORDER BY Reputation DESC) AS QuintileNumber,
	DisplayName,
	Reputation
FROM Users;

--Question 08
SELECT 
	PostTypeId,
	ROW_NUMBER() OVER(PARTITION BY PostTypeId ORDER BY Score DESC) AS RankWithinType,
	Title,
	Score
FROM Posts;


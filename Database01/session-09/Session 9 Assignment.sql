USE StackOverflow2010;

-- Question 01
CREATE NONCLUSTERED INDEX IX_Posts_OwnerUserId_Score_Desc 
ON Posts(OwnerUserId, Score DESC)
INCLUDE (Id, Title, CreationDate, ViewCount);

SET STATISTICS IO, TIME ON;

SELECT
    Id,
    Title,
    Score,
    CreationDate,
    ViewCount
FROM dbo.Posts
WHERE OwnerUserId = 5
  AND Score > 50
ORDER BY Score DESC;

SET STATISTICS IO, TIME OFF;

EXEC sp_helpindex 'dbo.Posts';

-- Question 02
CREATE NONCLUSTERED INDEX IX_Posts_HighValue_Score_Desc
ON Posts(Score DESC)
INCLUDE (Id, Title, OwnerUserId, ViewCount)
WHERE Score > 100 AND Title IS NOT NULL;

SET STATISTICS IO, TIME ON;

SELECT
    Id,
    Title,
    Score,
    OwnerUserId,
    ViewCount
FROM dbo.Posts
WHERE Score > 100
  AND Title IS NOT NULL
ORDER BY Score DESC;

SET STATISTICS IO, TIME OFF;

EXEC sp_helpindex 'dbo.Posts';

/*
(D)
Because this filtered covering index (Score > 100 AND Title IS NOT NULL, key Score DESC, with INCLUDE columns):

Smaller and faster to read: Stores only matching rows, cutting logical reads and memory use.

Lower write cost: Skips maintenance on rows outside the filter during INSERT, UPDATE, and DELETE.

No key lookups or extra sorts: Covers all query columns and matches ORDER BY Score DESC.

More accurate statistics: Builds targeted stats for that subset only.
*/
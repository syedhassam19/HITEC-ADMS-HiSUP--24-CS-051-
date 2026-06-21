/* PATCH — run this once against your existing HiSUP_DB to fix the UserID UNIQUE bug.
   Finds the auto-generated UNIQUE constraint names (they're random, e.g. UQ__Faculty__...)
   on Students/Faculty/Staff.UserID and replaces each with a filtered unique index instead. */
USE HiSUP_DB;
GO

DECLARE @sql NVARCHAR(MAX) = N'';

SELECT @sql = @sql + 'ALTER TABLE ' + QUOTENAME(t.name) + ' DROP CONSTRAINT ' + QUOTENAME(kc.name) + ';' + CHAR(10)
FROM sys.key_constraints kc
JOIN sys.tables t ON kc.parent_object_id = t.object_id
JOIN sys.index_columns ic ON ic.object_id = t.object_id AND ic.index_id = kc.unique_index_id
JOIN sys.columns c ON c.object_id = t.object_id AND c.column_id = ic.column_id
WHERE t.name IN ('Students','Faculty','Staff') AND c.name = 'UserID' AND kc.type = 'UQ';

PRINT @sql;
EXEC sp_executesql @sql;
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'UX_Students_UserID')
    CREATE UNIQUE INDEX UX_Students_UserID ON Students(UserID) WHERE UserID IS NOT NULL;
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'UX_Faculty_UserID')
    CREATE UNIQUE INDEX UX_Faculty_UserID ON Faculty(UserID) WHERE UserID IS NOT NULL;
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'UX_Staff_UserID')
    CREATE UNIQUE INDEX UX_Staff_UserID ON Staff(UserID) WHERE UserID IS NOT NULL;
GO

PRINT 'Patch applied — UserID columns now allow multiple NULLs, unique only when set.';
GO

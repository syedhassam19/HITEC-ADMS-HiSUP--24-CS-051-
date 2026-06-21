/* Restore demonstration — for the project report, run this against a renamed/test database
   and screenshot the output. */

RESTORE DATABASE HiSUP_DB_Restored
FROM DISK = 'C:\Backups\HiSUP_DB_Full.bak'
WITH MOVE 'HiSUP_DB' TO 'C:\Backups\HiSUP_DB_Restored.mdf',
     MOVE 'HiSUP_DB_log' TO 'C:\Backups\HiSUP_DB_Restored.ldf',
     NORECOVERY, REPLACE;
GO

RESTORE DATABASE HiSUP_DB_Restored
FROM DISK = 'C:\Backups\HiSUP_DB_Diff.bak'
WITH RECOVERY;
GO

-- Verify:
USE HiSUP_DB_Restored;
SELECT COUNT(*) AS StudentCount FROM Students;

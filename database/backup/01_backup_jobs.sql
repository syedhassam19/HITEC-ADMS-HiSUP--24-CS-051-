/* Full + differential backup jobs for HiSUP_DB. Adjust the disk path for your environment. */

-- Full backup (run weekly / before major changes)
BACKUP DATABASE HiSUP_DB
TO DISK = 'C:\Backups\HiSUP_DB_Full.bak'
WITH FORMAT, INIT, NAME = 'HiSUP_DB-Full Backup', COMPRESSION;
GO

-- Differential backup (run daily — only changes since the last full backup)
BACKUP DATABASE HiSUP_DB
TO DISK = 'C:\Backups\HiSUP_DB_Diff.bak'
WITH DIFFERENTIAL, NAME = 'HiSUP_DB-Differential Backup', COMPRESSION;
GO

-- Recreate as a SQL Server Agent job (run on the target instance):
-- USE msdb;
-- EXEC sp_add_job @job_name = 'HiSUP_DB_FullBackup_Weekly';
-- EXEC sp_add_jobstep @job_name='HiSUP_DB_FullBackup_Weekly', @step_name='FullBackup',
--      @subsystem='TSQL', @command='BACKUP DATABASE HiSUP_DB TO DISK=''C:\Backups\HiSUP_DB_Full.bak'' WITH FORMAT, COMPRESSION;';
-- EXEC sp_add_schedule @schedule_name='Weekly_Sun_2AM', @freq_type=8, @freq_interval=1, @active_start_time=020000;
-- EXEC sp_attach_schedule @job_name='HiSUP_DB_FullBackup_Weekly', @schedule_name='Weekly_Sun_2AM';
-- EXEC sp_add_jobserver @job_name='HiSUP_DB_FullBackup_Weekly';

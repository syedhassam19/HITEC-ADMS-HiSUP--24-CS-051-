/* AFTER INSERT, UPDATE, DELETE on Students: writes full before/after snapshot to AuditLog. */
CREATE OR ALTER TRIGGER trg_AuditStudentUpdate
ON Students
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Op NVARCHAR(10) =
        CASE WHEN EXISTS(SELECT 1 FROM inserted) AND EXISTS(SELECT 1 FROM deleted) THEN 'UPDATE'
             WHEN EXISTS(SELECT 1 FROM inserted) THEN 'INSERT'
             ELSE 'DELETE' END;

    INSERT INTO AuditLog (TableName, Operation, RecordID, OldValue, NewValue, ChangedBy)
    SELECT 'Students', @Op,
           CAST(COALESCE(i.StudentID, d.StudentID) AS NVARCHAR(20)),
           (SELECT d.* FOR JSON AUTO),
           (SELECT i.* FOR JSON AUTO),
           SUSER_SNAME()
    FROM inserted i FULL OUTER JOIN deleted d ON i.StudentID = d.StudentID;
END;
GO

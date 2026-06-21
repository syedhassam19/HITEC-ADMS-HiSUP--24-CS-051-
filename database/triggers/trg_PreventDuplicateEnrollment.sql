/* INSTEAD OF INSERT: blocks duplicate enrollment attempts at the trigger level
   (defense-in-depth alongside the UNIQUE constraint and the proc-level check). */
CREATE OR ALTER TRIGGER trg_PreventDuplicateEnrollment
ON Enrollments
INSTEAD OF INSERT
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (
        SELECT 1 FROM inserted i
        JOIN Enrollments e ON e.StudentID = i.StudentID AND e.SectionID = i.SectionID
    )
    BEGIN
        RAISERROR('Duplicate enrollment blocked by trg_PreventDuplicateEnrollment.', 16, 1);
        RETURN;
    END

    INSERT INTO Enrollments (StudentID, SectionID, EnrollDate, Status)
    SELECT StudentID, SectionID, ISNULL(EnrollDate, SYSDATETIME()), ISNULL(Status,'Active') FROM inserted;
END;
GO

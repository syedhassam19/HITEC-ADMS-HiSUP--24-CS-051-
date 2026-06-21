/* AFTER INSERT, UPDATE: recalculate the student's CGPA whenever a grade changes. */
CREATE OR ALTER TRIGGER trg_AfterGradeInsert
ON Grades
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @StudentID INT;
    SELECT TOP 1 @StudentID = e.StudentID
    FROM inserted i JOIN Enrollments e ON e.EnrollmentID = i.EnrollmentID;

    IF @StudentID IS NOT NULL
        UPDATE Students SET CGPA = dbo.fn_CalculateCGPA(@StudentID) WHERE StudentID = @StudentID;
END;
GO

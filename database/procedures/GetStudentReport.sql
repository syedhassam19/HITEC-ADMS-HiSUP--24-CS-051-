/* Single-call dashboard report for one student. */
CREATE OR ALTER PROCEDURE GetStudentReport
    @StudentID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM vw_StudentDashboard WHERE StudentID = @StudentID;
END;
GO

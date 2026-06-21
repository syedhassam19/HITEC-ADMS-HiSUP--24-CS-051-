/* Returns the full academic transcript for a student using a CTE. */
CREATE OR ALTER PROCEDURE GenerateTranscript
    @StudentID INT
AS
BEGIN
    SET NOCOUNT ON;
    ;WITH Transcript AS (
        SELECT c.CourseCode, c.CourseTitle, c.CreditHours, s.Semester,
               g.Marks, g.LetterGrade, g.GradePoints
        FROM Enrollments e
        JOIN Sections s ON e.SectionID = s.SectionID
        JOIN Courses c ON s.CourseID = c.CourseID
        LEFT JOIN Grades g ON g.EnrollmentID = e.EnrollmentID
        WHERE e.StudentID = @StudentID
    )
    SELECT * , SUM(CreditHours * GradePoints) OVER() / NULLIF(SUM(CreditHours) OVER(),0) AS OverallCGPA
    FROM Transcript
    ORDER BY Semester;
END;
GO

CREATE OR ALTER FUNCTION fn_CalculateCGPA (@StudentID INT)
RETURNS DECIMAL(3,2)
AS
BEGIN
    DECLARE @CGPA DECIMAL(3,2);
    SELECT @CGPA = SUM(c.CreditHours * g.GradePoints) / NULLIF(SUM(c.CreditHours),0)
    FROM Enrollments e
    JOIN Sections s ON e.SectionID = s.SectionID
    JOIN Courses c ON s.CourseID = c.CourseID
    JOIN Grades g ON g.EnrollmentID = e.EnrollmentID
    WHERE e.StudentID = @StudentID AND g.GradePoints IS NOT NULL;
    RETURN ISNULL(@CGPA, 0.00);
END;
GO

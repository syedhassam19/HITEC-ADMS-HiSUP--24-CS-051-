/* Faculty teaching-load report using RANK window function. */
CREATE OR ALTER PROCEDURE GetFacultyWorkload
    @DepartmentID INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT f.FacultyID, f.FirstName, f.LastName,
           COUNT(s.SectionID) AS SectionsTaught,
           SUM(c.CreditHours) AS TotalCreditHours,
           RANK() OVER (ORDER BY COUNT(s.SectionID) DESC) AS WorkloadRank
    FROM Faculty f
    LEFT JOIN Sections s ON s.FacultyID = f.FacultyID
    LEFT JOIN Courses c ON c.CourseID = s.CourseID
    WHERE (@DepartmentID IS NULL OR f.DepartmentID = @DepartmentID)
    GROUP BY f.FacultyID, f.FirstName, f.LastName;
END;
GO

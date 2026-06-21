/* Regular CTE + DENSE_RANK: top-ranked student in each department. */
CREATE OR ALTER PROCEDURE GetTopStudentPerDepartment
AS
BEGIN
    SET NOCOUNT ON;
    ;WITH RankedStudents AS (
        SELECT s.StudentID, s.FirstName, s.LastName, s.CGPA, d.DeptName,
               DENSE_RANK() OVER (PARTITION BY d.DepartmentID ORDER BY s.CGPA DESC) AS Rnk
        FROM Students s
        JOIN Departments d ON d.DepartmentID = s.DepartmentID
    )
    SELECT DeptName, FirstName, LastName, CGPA
    FROM RankedStudents
    WHERE Rnk = 1
    ORDER BY DeptName;
END;
GO

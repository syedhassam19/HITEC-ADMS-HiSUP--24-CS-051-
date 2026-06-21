/* Enrollment counts per department. */
CREATE OR ALTER PROCEDURE GetDepartmentEnrollment
AS
BEGIN
    SET NOCOUNT ON;
    SELECT d.DeptName, COUNT(DISTINCT st.StudentID) AS TotalStudents
    FROM Departments d
    LEFT JOIN Students st ON st.DepartmentID = d.DepartmentID
    GROUP BY d.DeptName
    ORDER BY TotalStudents DESC;
END;
GO

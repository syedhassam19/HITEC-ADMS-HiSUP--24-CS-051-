CREATE OR ALTER VIEW vw_DepartmentEnrollmentSummary
AS
SELECT d.DeptName, COUNT(DISTINCT s.StudentID) AS TotalStudents,
       AVG(s.CGPA) AS AvgCGPA
FROM Departments d
LEFT JOIN Students s ON s.DepartmentID = d.DepartmentID
GROUP BY d.DeptName;
GO

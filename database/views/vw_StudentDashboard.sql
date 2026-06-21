/* Per-student dashboard: GPA, attendance %, outstanding fee — uses window function for rank. */
CREATE OR ALTER VIEW vw_StudentDashboard
AS
SELECT s.StudentID, s.RegistrationNo, s.FirstName, s.LastName, s.CGPA,
       d.DeptName, p.ProgramName,
       RANK() OVER (PARTITION BY s.DepartmentID ORDER BY s.CGPA DESC) AS DeptRank,
       (SELECT ISNULL(SUM(Amount),0) FROM FeeStructure fs JOIN Programs pr ON pr.ProgramID = fs.ProgramID WHERE pr.ProgramID = s.ProgramID)
         - (SELECT ISNULL(SUM(AmountPaid),0) FROM FeePayments fp WHERE fp.StudentID = s.StudentID) AS OutstandingFeeApprox
FROM Students s
JOIN Departments d ON d.DepartmentID = s.DepartmentID
JOIN Programs p ON p.ProgramID = s.ProgramID;
GO

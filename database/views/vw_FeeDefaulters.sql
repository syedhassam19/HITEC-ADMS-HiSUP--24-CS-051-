CREATE OR ALTER VIEW vw_FeeDefaulters
AS
SELECT s.StudentID, s.RegistrationNo, s.FirstName, s.LastName,
       fs.Semester, dbo.fn_GetOutstandingFee(s.StudentID, fs.FeeStructureID) AS Outstanding
FROM Students s
JOIN Programs p ON p.ProgramID = s.ProgramID
JOIN FeeStructure fs ON fs.ProgramID = p.ProgramID
WHERE dbo.fn_GetOutstandingFee(s.StudentID, fs.FeeStructureID) > 0;
GO

CREATE OR ALTER VIEW vw_ResultCard
AS
SELECT r.StudentID, r.Semester, r.SGPA, r.CGPA, r.GeneratedDate
FROM Results r;
GO

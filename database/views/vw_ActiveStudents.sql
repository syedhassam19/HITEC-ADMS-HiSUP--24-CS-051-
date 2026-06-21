/* Updatable, schema-bound view: single base table, no aggregates -> can be used in UPDATE/INSERT. */
CREATE OR ALTER VIEW vw_ActiveStudents
WITH SCHEMABINDING
AS
SELECT StudentID, RegistrationNo, FirstName, LastName, Email, DepartmentID, ProgramID, CGPA, Status
FROM dbo.Students
WHERE Status = 'Active';
GO

/* Covering index for the enrollment-list query: all columns the query needs are in the
   index itself (via INCLUDE), so SQL Server never has to touch the base table (no key lookup). */
CREATE NONCLUSTERED INDEX IX_Enrollments_Covering
ON Enrollments(SectionID)
INCLUDE (StudentID, EnrollDate, Status);
GO

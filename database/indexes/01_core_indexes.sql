/* Non-clustered indexes on the most-queried foreign keys / date columns. */
CREATE NONCLUSTERED INDEX IX_Enrollments_StudentID ON Enrollments(StudentID);
GO
CREATE NONCLUSTERED INDEX IX_Enrollments_SectionID ON Enrollments(SectionID);
GO
CREATE NONCLUSTERED INDEX IX_FeePayments_PaymentDate ON FeePayments(PaymentDate);
GO
CREATE NONCLUSTERED INDEX IX_LibraryIssues_ReturnDate ON LibraryIssues(ReturnDate);
GO
CREATE NONCLUSTERED INDEX IX_Attendance_Student_Date ON AttendanceRecords(StudentID, AttendanceDate);
GO

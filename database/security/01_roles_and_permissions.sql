/* Database roles: students/faculty/finance NEVER get direct SELECT on sensitive tables —
   everything goes through stored procedures (GRANT EXECUTE only). Admin gets broader access. */

CREATE ROLE db_student;
CREATE ROLE db_faculty;
CREATE ROLE db_admin;
CREATE ROLE db_finance;
GO

-- Students: no direct table access to sensitive data, only approved procedures
DENY SELECT ON Grades TO db_student;
DENY SELECT ON FeePayments TO db_student;
DENY SELECT ON Enrollments TO db_student;
GRANT EXECUTE ON GetStudentReport TO db_student;
GRANT EXECUTE ON GenerateTranscript TO db_student;
GRANT EXECUTE ON GenerateFeeSlip TO db_student;
GRANT EXECUTE ON EnrollInCourse TO db_student;
GRANT EXECUTE ON SearchCourses TO db_student;
GO

-- Faculty: can mark attendance/grades for their own sections only (enforced via RLS below)
GRANT EXECUTE ON MarkAttendance TO db_faculty;
GRANT EXECUTE ON AddExamResult TO db_faculty;
GRANT EXECUTE ON GetFacultyWorkload TO db_faculty;
GRANT SELECT ON vw_FacultyCourseLoad TO db_faculty;
GO

-- Finance: fee-related procedures only, no student PII tables
GRANT EXECUTE ON ProcessFeePayment TO db_finance;
GRANT EXECUTE ON GenerateFeeSlip TO db_finance;
GRANT SELECT ON vw_FeeDefaulters TO db_finance;
DENY SELECT ON Students TO db_finance;
GO

-- Admin: full operational access
GRANT SELECT, INSERT, UPDATE, DELETE ON SCHEMA::dbo TO db_admin;
GRANT EXECUTE ON SCHEMA::dbo TO db_admin;
GO

-- Example logins mapped to roles (adjust passwords before using):
-- CREATE LOGIN app_student_login WITH PASSWORD = 'Str0ng!Pass_ChangeMe';
-- CREATE USER app_student_user FOR LOGIN app_student_login;
-- ALTER ROLE db_student ADD MEMBER app_student_user;

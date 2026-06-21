/* Row-Level Security: students see only their own rows; faculty see only their own sections.
   Implemented with a predicate function + security policy — NOT a WHERE clause in a proc,
   because RLS is enforced by SQL Server itself on every access path, including ad-hoc SSMS queries. */

CREATE SCHEMA Security;
GO

CREATE FUNCTION Security.fn_StudentAccessPredicate(@StudentID INT)
RETURNS TABLE
WITH SCHEMABINDING
AS
RETURN SELECT 1 AS AccessResult
WHERE @StudentID = CAST(SESSION_CONTEXT(N'CurrentStudentID') AS INT)
   OR IS_MEMBER('db_admin') = 1;
GO

CREATE FUNCTION Security.fn_FacultyAccessPredicate(@FacultyID INT)
RETURNS TABLE
WITH SCHEMABINDING
AS
RETURN SELECT 1 AS AccessResult
WHERE @FacultyID = CAST(SESSION_CONTEXT(N'CurrentFacultyID') AS INT)
   OR IS_MEMBER('db_admin') = 1;
GO

CREATE SECURITY POLICY Security.StudentDataPolicy
    ADD FILTER PREDICATE Security.fn_StudentAccessPredicate(StudentID) ON dbo.Enrollments,
    ADD FILTER PREDICATE Security.fn_StudentAccessPredicate(StudentID) ON dbo.FeePayments
WITH (STATE = ON);
GO

CREATE SECURITY POLICY Security.FacultySectionPolicy
    ADD FILTER PREDICATE Security.fn_FacultyAccessPredicate(FacultyID) ON dbo.Sections
WITH (STATE = ON);
GO

/* Grades needs a join-based predicate since it has no StudentID column directly. */
CREATE FUNCTION Security.fn_GradeAccessPredicate(@EnrollmentID INT)
RETURNS TABLE
WITH SCHEMABINDING
AS
RETURN SELECT 1 AS AccessResult
WHERE EXISTS (
    SELECT 1 FROM dbo.Enrollments e
    WHERE e.EnrollmentID = @EnrollmentID
      AND e.StudentID = CAST(SESSION_CONTEXT(N'CurrentStudentID') AS INT)
) OR IS_MEMBER('db_admin') = 1;
GO

CREATE SECURITY POLICY Security.GradeAccessPolicy
    ADD FILTER PREDICATE Security.fn_GradeAccessPredicate(EnrollmentID) ON dbo.Grades
WITH (STATE = ON);
GO

-- The application sets session context right after opening a connection, e.g.:
-- EXEC sp_set_session_context @key = N'CurrentStudentID', @value = 17;

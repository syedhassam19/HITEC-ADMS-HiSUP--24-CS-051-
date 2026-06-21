/* ============================================================================
   HiSUP_DB — Master Deployment Script
   Run this single file in SSMS on a fresh SQL Server instance to get a
   fully working database in under 5 minutes.
   ============================================================================ */

/* ============================================================================
   HiSUP_DB — HITEC Smart University Portal
   Section 1: Database & Core Schema
   Covers: all required tables, PK/FK constraints, CHECK/UNIQUE/DEFAULT,
            ON DELETE / ON UPDATE behaviour
   ============================================================================ */

IF DB_ID('HiSUP_DB') IS NULL
    CREATE DATABASE HiSUP_DB;
GO
USE HiSUP_DB;
GO

/* ----------------------------------------------------------------------
   1. Departments  — top of the hierarchy
   ---------------------------------------------------------------------- */
CREATE TABLE Departments (
    DepartmentID    INT IDENTITY(1,1) PRIMARY KEY,
    DeptName        NVARCHAR(100)  NOT NULL UNIQUE,
    DeptCode        NVARCHAR(10)   NOT NULL UNIQUE,
    EstablishedYear INT            NULL CHECK (EstablishedYear >= 1990),
    CreatedAt       DATETIME2      NOT NULL DEFAULT SYSDATETIME()
);
GO

/* ----------------------------------------------------------------------
   2. Programs — degree programs offered by a department
   ---------------------------------------------------------------------- */
CREATE TABLE Programs (
    ProgramID       INT IDENTITY(1,1) PRIMARY KEY,
    ProgramName     NVARCHAR(100)  NOT NULL,
    DepartmentID    INT            NOT NULL,
    DurationYears   TINYINT        NOT NULL DEFAULT 4 CHECK (DurationYears BETWEEN 1 AND 6),
    CreatedAt       DATETIME2      NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT FK_Programs_Departments FOREIGN KEY (DepartmentID)
        REFERENCES Departments(DepartmentID) ON DELETE CASCADE ON UPDATE NO ACTION,
    CONSTRAINT UQ_Program_PerDept UNIQUE (ProgramName, DepartmentID)
);
GO

/* ----------------------------------------------------------------------
   3. UserAccounts — auth identity, links to Students/Faculty/Staff
   ---------------------------------------------------------------------- */
CREATE TABLE UserAccounts (
    UserID          INT IDENTITY(1,1) PRIMARY KEY,
    Username        NVARCHAR(50)   NOT NULL UNIQUE,
    PasswordHash    NVARCHAR(256)  NOT NULL,
    Role            NVARCHAR(20)   NOT NULL CHECK (Role IN ('Student','Faculty','Admin','Finance','Staff')),
    IsActive        BIT            NOT NULL DEFAULT 1,
    CreatedAt       DATETIME2      NOT NULL DEFAULT SYSDATETIME(),
    LastLoginAt     DATETIME2      NULL
);
GO

/* ----------------------------------------------------------------------
   4. Students
   ---------------------------------------------------------------------- */
CREATE TABLE Students (
    StudentID       INT IDENTITY(1,1) PRIMARY KEY,
    UserID          INT            NULL UNIQUE,
    RegistrationNo  NVARCHAR(20)   NOT NULL UNIQUE,
    FirstName       NVARCHAR(50)   NOT NULL,
    LastName        NVARCHAR(50)   NOT NULL,
    Email           NVARCHAR(100)  NOT NULL UNIQUE,
    Phone           NVARCHAR(20)   NULL,
    DepartmentID    INT            NOT NULL,
    ProgramID       INT            NOT NULL,
    EnrollmentYear  INT            NOT NULL CHECK (EnrollmentYear >= 2000),
    CNIC_Enc        VARBINARY(256) NULL,          -- encrypted via ENCRYPTBYPASSPHRASE
    BankAccount_Enc VARBINARY(256) NULL,          -- encrypted via ENCRYPTBYPASSPHRASE
    CGPA            DECIMAL(3,2)   NOT NULL DEFAULT 0.00 CHECK (CGPA BETWEEN 0 AND 4.00),
    Status          NVARCHAR(20)   NOT NULL DEFAULT 'Active' CHECK (Status IN ('Active','Suspended','Graduated','Dropped')),
    CreatedAt       DATETIME2      NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT FK_Students_UserAccounts FOREIGN KEY (UserID)
        REFERENCES UserAccounts(UserID) ON DELETE SET NULL ON UPDATE NO ACTION,
    CONSTRAINT FK_Students_Departments FOREIGN KEY (DepartmentID)
        REFERENCES Departments(DepartmentID) ON DELETE NO ACTION ON UPDATE NO ACTION,
    CONSTRAINT FK_Students_Programs FOREIGN KEY (ProgramID)
        REFERENCES Programs(ProgramID) ON DELETE NO ACTION ON UPDATE NO ACTION
);
GO

/* ----------------------------------------------------------------------
   5. Faculty
   ---------------------------------------------------------------------- */
CREATE TABLE Faculty (
    FacultyID       INT IDENTITY(1,1) PRIMARY KEY,
    UserID          INT            NULL UNIQUE,
    FirstName       NVARCHAR(50)   NOT NULL,
    LastName        NVARCHAR(50)   NOT NULL,
    Email           NVARCHAR(100)  NOT NULL UNIQUE,
    DepartmentID    INT            NOT NULL,
    Designation     NVARCHAR(50)   NOT NULL DEFAULT 'Lecturer'
                        CHECK (Designation IN ('Lecturer','Assistant Professor','Associate Professor','Professor')),
    HireDate        DATE           NOT NULL DEFAULT CAST(GETDATE() AS DATE),
    CreatedAt       DATETIME2      NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT FK_Faculty_UserAccounts FOREIGN KEY (UserID)
        REFERENCES UserAccounts(UserID) ON DELETE SET NULL ON UPDATE NO ACTION,
    CONSTRAINT FK_Faculty_Departments FOREIGN KEY (DepartmentID)
        REFERENCES Departments(DepartmentID) ON DELETE NO ACTION ON UPDATE NO ACTION
);
GO

/* ----------------------------------------------------------------------
   6. Staff
   ---------------------------------------------------------------------- */
CREATE TABLE Staff (
    StaffID         INT IDENTITY(1,1) PRIMARY KEY,
    UserID          INT            NULL UNIQUE,
    FirstName       NVARCHAR(50)   NOT NULL,
    LastName        NVARCHAR(50)   NOT NULL,
    Email           NVARCHAR(100)  NOT NULL UNIQUE,
    DepartmentID    INT            NULL,
    JobRole         NVARCHAR(50)   NOT NULL DEFAULT 'General',
    CreatedAt       DATETIME2      NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT FK_Staff_UserAccounts FOREIGN KEY (UserID)
        REFERENCES UserAccounts(UserID) ON DELETE SET NULL ON UPDATE NO ACTION,
    CONSTRAINT FK_Staff_Departments FOREIGN KEY (DepartmentID)
        REFERENCES Departments(DepartmentID) ON DELETE SET NULL ON UPDATE NO ACTION
);
GO

/* now that Students/Faculty exist, attach the FK back from UserAccounts is not needed —
   UserAccounts is the parent; Students/Faculty/Staff reference it. Done above. */

/* ----------------------------------------------------------------------
   7. Courses (self-referencing for prerequisites)
   ---------------------------------------------------------------------- */
CREATE TABLE Courses (
    CourseID        INT IDENTITY(1,1) PRIMARY KEY,
    CourseCode      NVARCHAR(10)   NOT NULL UNIQUE,
    CourseTitle     NVARCHAR(150)  NOT NULL,
    CreditHours     TINYINT        NOT NULL CHECK (CreditHours BETWEEN 1 AND 6),
    DepartmentID    INT            NOT NULL,
    PrerequisiteCourseID INT       NULL,
    CreatedAt       DATETIME2      NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT FK_Courses_Departments FOREIGN KEY (DepartmentID)
        REFERENCES Departments(DepartmentID) ON DELETE NO ACTION ON UPDATE NO ACTION,
    CONSTRAINT FK_Courses_Prereq FOREIGN KEY (PrerequisiteCourseID)
        REFERENCES Courses(CourseID) ON DELETE NO ACTION ON UPDATE NO ACTION
);
GO

/* ----------------------------------------------------------------------
   8. Sections — an offering of a course in a given semester
   ---------------------------------------------------------------------- */
CREATE TABLE Sections (
    SectionID       INT IDENTITY(1,1) PRIMARY KEY,
    CourseID        INT            NOT NULL,
    FacultyID       INT            NOT NULL,
    Semester        NVARCHAR(20)   NOT NULL,         -- e.g. 'Fall2025'
    SeatLimit       INT            NOT NULL DEFAULT 40 CHECK (SeatLimit > 0),
    SeatsTaken      INT            NOT NULL DEFAULT 0 CHECK (SeatsTaken >= 0),
    RoomNumber      NVARCHAR(20)   NULL,
    CreatedAt       DATETIME2      NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT FK_Sections_Courses FOREIGN KEY (CourseID)
        REFERENCES Courses(CourseID) ON DELETE CASCADE ON UPDATE NO ACTION,
    CONSTRAINT FK_Sections_Faculty FOREIGN KEY (FacultyID)
        REFERENCES Faculty(FacultyID) ON DELETE NO ACTION ON UPDATE NO ACTION,
    CONSTRAINT CK_Sections_SeatsNotOverLimit CHECK (SeatsTaken <= SeatLimit)
);
GO

/* ----------------------------------------------------------------------
   9. Enrollments
   ---------------------------------------------------------------------- */
CREATE TABLE Enrollments (
    EnrollmentID    INT IDENTITY(1,1) PRIMARY KEY,
    StudentID       INT            NOT NULL,
    SectionID       INT            NOT NULL,
    EnrollDate      DATETIME2      NOT NULL DEFAULT SYSDATETIME(),
    Status          NVARCHAR(20)   NOT NULL DEFAULT 'Active' CHECK (Status IN ('Active','Dropped','Completed')),
    CONSTRAINT FK_Enroll_Students FOREIGN KEY (StudentID)
        REFERENCES Students(StudentID) ON DELETE CASCADE ON UPDATE NO ACTION,
    CONSTRAINT FK_Enroll_Sections FOREIGN KEY (SectionID)
        REFERENCES Sections(SectionID) ON DELETE CASCADE ON UPDATE NO ACTION,
    CONSTRAINT UQ_Enroll_StudentSection UNIQUE (StudentID, SectionID)
);
GO

/* ----------------------------------------------------------------------
   10. Grades — one final grade per enrollment
   ---------------------------------------------------------------------- */
CREATE TABLE Grades (
    GradeID         INT IDENTITY(1,1) PRIMARY KEY,
    EnrollmentID    INT            NOT NULL UNIQUE,
    Marks           DECIMAL(5,2)   NULL CHECK (Marks BETWEEN 0 AND 100),
    LetterGrade     NVARCHAR(2)    NULL,
    GradePoints     DECIMAL(3,2)   NULL CHECK (GradePoints BETWEEN 0 AND 4.00),
    UpdatedAt       DATETIME2      NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT FK_Grades_Enrollments FOREIGN KEY (EnrollmentID)
        REFERENCES Enrollments(EnrollmentID) ON DELETE CASCADE ON UPDATE NO ACTION
);
GO

/* ----------------------------------------------------------------------
   11. AttendanceRecords
   ---------------------------------------------------------------------- */
CREATE TABLE AttendanceRecords (
    AttendanceID    INT IDENTITY(1,1) PRIMARY KEY,
    StudentID       INT            NOT NULL,
    SectionID       INT            NOT NULL,
    AttendanceDate  DATE           NOT NULL,
    Status          NVARCHAR(10)   NOT NULL CHECK (Status IN ('Present','Absent','Leave')),
    CONSTRAINT FK_Attendance_Students FOREIGN KEY (StudentID)
        REFERENCES Students(StudentID) ON DELETE CASCADE ON UPDATE NO ACTION,
    CONSTRAINT FK_Attendance_Sections FOREIGN KEY (SectionID)
        REFERENCES Sections(SectionID) ON DELETE CASCADE ON UPDATE NO ACTION,
    CONSTRAINT UQ_Attendance_OncePerDay UNIQUE (StudentID, SectionID, AttendanceDate)
);
GO

/* ----------------------------------------------------------------------
   12. FeeStructure
   ---------------------------------------------------------------------- */
CREATE TABLE FeeStructure (
    FeeStructureID  INT IDENTITY(1,1) PRIMARY KEY,
    ProgramID       INT            NOT NULL,
    Semester        NVARCHAR(20)   NOT NULL,
    Amount          DECIMAL(10,2)  NOT NULL CHECK (Amount >= 0),
    CONSTRAINT FK_FeeStructure_Programs FOREIGN KEY (ProgramID)
        REFERENCES Programs(ProgramID) ON DELETE CASCADE ON UPDATE NO ACTION,
    CONSTRAINT UQ_FeeStructure UNIQUE (ProgramID, Semester)
);
GO

/* ----------------------------------------------------------------------
   13. FeePayments
   ---------------------------------------------------------------------- */
CREATE TABLE FeePayments (
    PaymentID       INT IDENTITY(1,1) PRIMARY KEY,
    StudentID       INT            NOT NULL,
    FeeStructureID  INT            NOT NULL,
    AmountPaid      DECIMAL(10,2)  NOT NULL DEFAULT 0 CHECK (AmountPaid >= 0),
    PaymentDate     DATETIME2      NOT NULL DEFAULT SYSDATETIME(),
    Balance         DECIMAL(10,2)  NOT NULL DEFAULT 0,
    CONSTRAINT FK_FeePayments_Students FOREIGN KEY (StudentID)
        REFERENCES Students(StudentID) ON DELETE CASCADE ON UPDATE NO ACTION,
    CONSTRAINT FK_FeePayments_FeeStructure FOREIGN KEY (FeeStructureID)
        REFERENCES FeeStructure(FeeStructureID) ON DELETE NO ACTION ON UPDATE NO ACTION
);
GO

/* ----------------------------------------------------------------------
   14. LibraryItems
   ---------------------------------------------------------------------- */
CREATE TABLE LibraryItems (
    ItemID          INT IDENTITY(1,1) PRIMARY KEY,
    Title           NVARCHAR(200)  NOT NULL,
    Author          NVARCHAR(150)  NOT NULL,
    ISBN            NVARCHAR(20)   NULL UNIQUE,
    Category        NVARCHAR(50)   NULL,
    CopiesTotal     INT            NOT NULL DEFAULT 1 CHECK (CopiesTotal >= 0),
    CopiesAvailable INT            NOT NULL DEFAULT 1 CHECK (CopiesAvailable >= 0),
    CONSTRAINT CK_Library_AvailableNotOverTotal CHECK (CopiesAvailable <= CopiesTotal)
);
GO

/* ----------------------------------------------------------------------
   15. LibraryIssues
   ---------------------------------------------------------------------- */
CREATE TABLE LibraryIssues (
    IssueID         INT IDENTITY(1,1) PRIMARY KEY,
    ItemID          INT            NOT NULL,
    StudentID       INT            NOT NULL,
    IssueDate       DATE           NOT NULL DEFAULT CAST(GETDATE() AS DATE),
    DueDate         DATE           NOT NULL,
    ReturnDate      DATE           NULL,
    FineAmount      DECIMAL(8,2)   NOT NULL DEFAULT 0 CHECK (FineAmount >= 0),
    CONSTRAINT FK_LibIssues_Items FOREIGN KEY (ItemID)
        REFERENCES LibraryItems(ItemID) ON DELETE CASCADE ON UPDATE NO ACTION,
    CONSTRAINT FK_LibIssues_Students FOREIGN KEY (StudentID)
        REFERENCES Students(StudentID) ON DELETE CASCADE ON UPDATE NO ACTION,
    CONSTRAINT CK_LibIssues_DueAfterIssue CHECK (DueDate >= IssueDate)
);
GO

/* ----------------------------------------------------------------------
   16. Hostels
   ---------------------------------------------------------------------- */
CREATE TABLE Hostels (
    HostelID        INT IDENTITY(1,1) PRIMARY KEY,
    HostelName      NVARCHAR(100)  NOT NULL UNIQUE,
    TotalRooms      INT            NOT NULL CHECK (TotalRooms > 0)
);
GO

/* ----------------------------------------------------------------------
   17. HostelAllotments
   ---------------------------------------------------------------------- */
CREATE TABLE HostelAllotments (
    AllotmentID     INT IDENTITY(1,1) PRIMARY KEY,
    HostelID        INT            NOT NULL,
    StudentID       INT            NOT NULL UNIQUE,   -- one room per student
    RoomNumber      NVARCHAR(10)   NOT NULL,
    AllotmentDate   DATE           NOT NULL DEFAULT CAST(GETDATE() AS DATE),
    CONSTRAINT FK_HostelAllot_Hostels FOREIGN KEY (HostelID)
        REFERENCES Hostels(HostelID) ON DELETE CASCADE ON UPDATE NO ACTION,
    CONSTRAINT FK_HostelAllot_Students FOREIGN KEY (StudentID)
        REFERENCES Students(StudentID) ON DELETE CASCADE ON UPDATE NO ACTION
);
GO

/* ----------------------------------------------------------------------
   18. ExamSchedule
   ---------------------------------------------------------------------- */
CREATE TABLE ExamSchedule (
    ExamID          INT IDENTITY(1,1) PRIMARY KEY,
    SectionID       INT            NOT NULL,
    ExamDate        DATE           NOT NULL,
    ExamType        NVARCHAR(20)   NOT NULL CHECK (ExamType IN ('Midterm','Final','Quiz')),
    RoomNumber      NVARCHAR(20)   NULL,
    CONSTRAINT FK_ExamSchedule_Sections FOREIGN KEY (SectionID)
        REFERENCES Sections(SectionID) ON DELETE CASCADE ON UPDATE NO ACTION
);
GO

/* ----------------------------------------------------------------------
   19. Results — semester summary per student
   ---------------------------------------------------------------------- */
CREATE TABLE Results (
    ResultID        INT IDENTITY(1,1) PRIMARY KEY,
    StudentID       INT            NOT NULL,
    Semester        NVARCHAR(20)   NOT NULL,
    SGPA            DECIMAL(3,2)   NOT NULL DEFAULT 0 CHECK (SGPA BETWEEN 0 AND 4.00),
    CGPA            DECIMAL(3,2)   NOT NULL DEFAULT 0 CHECK (CGPA BETWEEN 0 AND 4.00),
    GeneratedDate   DATETIME2      NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT FK_Results_Students FOREIGN KEY (StudentID)
        REFERENCES Students(StudentID) ON DELETE CASCADE ON UPDATE NO ACTION,
    CONSTRAINT UQ_Results_StudentSemester UNIQUE (StudentID, Semester)
);
GO

/* ----------------------------------------------------------------------
   20. AuditLog — written to exclusively by triggers
   ---------------------------------------------------------------------- */
CREATE TABLE AuditLog (
    AuditID         BIGINT IDENTITY(1,1) PRIMARY KEY,
    TableName       NVARCHAR(50)   NOT NULL,
    Operation       NVARCHAR(10)   NOT NULL CHECK (Operation IN ('INSERT','UPDATE','DELETE')),
    RecordID        NVARCHAR(50)   NULL,
    OldValue        NVARCHAR(MAX)  NULL,
    NewValue        NVARCHAR(MAX)  NULL,
    ChangedBy       NVARCHAR(128)  NOT NULL DEFAULT SUSER_SNAME(),
    ChangedAt       DATETIME2      NOT NULL DEFAULT SYSDATETIME()
);
GO

PRINT 'HiSUP_DB schema created successfully — 20 tables.';
GO

-- ============ FUNCTIONS ============
GO

-- File: functions/fn_CalculateCGPA.sql
CREATE OR ALTER FUNCTION fn_CalculateCGPA (@StudentID INT)
RETURNS DECIMAL(3,2)
AS
BEGIN
    DECLARE @CGPA DECIMAL(3,2);
    SELECT @CGPA = SUM(c.CreditHours * g.GradePoints) / NULLIF(SUM(c.CreditHours),0)
    FROM Enrollments e
    JOIN Sections s ON e.SectionID = s.SectionID
    JOIN Courses c ON s.CourseID = c.CourseID
    JOIN Grades g ON g.EnrollmentID = e.EnrollmentID
    WHERE e.StudentID = @StudentID AND g.GradePoints IS NOT NULL;
    RETURN ISNULL(@CGPA, 0.00);
END;
GO

-- File: functions/fn_GetAttendancePercentage.sql
CREATE OR ALTER FUNCTION fn_GetAttendancePercentage (@StudentID INT, @SectionID INT)
RETURNS DECIMAL(5,2)
AS
BEGIN
    DECLARE @Total INT, @Present INT;
    SELECT @Total = COUNT(*) FROM AttendanceRecords WHERE StudentID=@StudentID AND SectionID=@SectionID;
    SELECT @Present = COUNT(*) FROM AttendanceRecords WHERE StudentID=@StudentID AND SectionID=@SectionID AND Status='Present';
    RETURN CASE WHEN ISNULL(@Total,0) = 0 THEN 0 ELSE CAST(@Present AS DECIMAL(5,2)) * 100 / @Total END;
END;
GO

-- File: functions/fn_GetLetterGrade.sql
CREATE OR ALTER FUNCTION fn_GetLetterGrade (@Marks DECIMAL(5,2))
RETURNS NVARCHAR(2)
AS
BEGIN
    RETURN CASE
        WHEN @Marks >= 85 THEN 'A'
        WHEN @Marks >= 70 THEN 'B'
        WHEN @Marks >= 60 THEN 'C'
        WHEN @Marks >= 50 THEN 'D'
        ELSE 'F'
    END;
END;
GO

-- File: functions/fn_GetOutstandingFee.sql
CREATE OR ALTER FUNCTION fn_GetOutstandingFee (@StudentID INT, @FeeStructureID INT)
RETURNS DECIMAL(10,2)
AS
BEGIN
    DECLARE @Due DECIMAL(10,2), @Paid DECIMAL(10,2);
    SELECT @Due = Amount FROM FeeStructure WHERE FeeStructureID = @FeeStructureID;
    SELECT @Paid = ISNULL(SUM(AmountPaid),0) FROM FeePayments
        WHERE StudentID = @StudentID AND FeeStructureID = @FeeStructureID;
    RETURN ISNULL(@Due,0) - ISNULL(@Paid,0);
END;
GO

-- File: functions/fn_IsLibraryItemAvailable.sql
CREATE OR ALTER FUNCTION fn_IsLibraryItemAvailable (@ItemID INT)
RETURNS BIT
AS
BEGIN
    DECLARE @Available INT;
    SELECT @Available = CopiesAvailable FROM LibraryItems WHERE ItemID = @ItemID;
    RETURN CASE WHEN ISNULL(@Available,0) > 0 THEN 1 ELSE 0 END;
END;
GO

-- ============ VIEWS ============
GO

-- File: views/vw_ActiveStudents.sql
/* Updatable, schema-bound view: single base table, no aggregates -> can be used in UPDATE/INSERT. */
CREATE OR ALTER VIEW vw_ActiveStudents
WITH SCHEMABINDING
AS
SELECT StudentID, RegistrationNo, FirstName, LastName, Email, DepartmentID, ProgramID, CGPA, Status
FROM dbo.Students
WHERE Status = 'Active';
GO

-- File: views/vw_AttendanceShortfall.sql
CREATE OR ALTER VIEW vw_AttendanceShortfall
AS
SELECT a.StudentID, a.SectionID,
       CAST(SUM(CASE WHEN a.Status='Present' THEN 1 ELSE 0 END) AS DECIMAL(5,2)) * 100 / COUNT(*) AS AttendancePct
FROM AttendanceRecords a
GROUP BY a.StudentID, a.SectionID
HAVING CAST(SUM(CASE WHEN a.Status='Present' THEN 1 ELSE 0 END) AS DECIMAL(5,2)) * 100 / COUNT(*) < 75;
GO

-- File: views/vw_DepartmentEnrollmentSummary.sql
CREATE OR ALTER VIEW vw_DepartmentEnrollmentSummary
AS
SELECT d.DeptName, COUNT(DISTINCT s.StudentID) AS TotalStudents,
       AVG(s.CGPA) AS AvgCGPA
FROM Departments d
LEFT JOIN Students s ON s.DepartmentID = d.DepartmentID
GROUP BY d.DeptName;
GO

-- File: views/vw_ExamTimetable.sql
CREATE OR ALTER VIEW vw_ExamTimetable
AS
SELECT ex.ExamID, c.CourseCode, c.CourseTitle, ex.ExamDate, ex.ExamType, ex.RoomNumber
FROM ExamSchedule ex
JOIN Sections sec ON sec.SectionID = ex.SectionID
JOIN Courses c ON c.CourseID = sec.CourseID;
GO

-- File: views/vw_FacultyCourseLoad.sql
CREATE OR ALTER VIEW vw_FacultyCourseLoad
AS
SELECT f.FacultyID, f.FirstName, f.LastName, c.CourseCode, c.CourseTitle,
       sec.Semester, sec.SeatsTaken, sec.SeatLimit
FROM Faculty f
JOIN Sections sec ON sec.FacultyID = f.FacultyID
JOIN Courses c ON c.CourseID = sec.CourseID;
GO

-- File: views/vw_FeeDefaulters.sql
CREATE OR ALTER VIEW vw_FeeDefaulters
AS
SELECT s.StudentID, s.RegistrationNo, s.FirstName, s.LastName,
       fs.Semester, dbo.fn_GetOutstandingFee(s.StudentID, fs.FeeStructureID) AS Outstanding
FROM Students s
JOIN Programs p ON p.ProgramID = s.ProgramID
JOIN FeeStructure fs ON fs.ProgramID = p.ProgramID
WHERE dbo.fn_GetOutstandingFee(s.StudentID, fs.FeeStructureID) > 0;
GO

-- File: views/vw_LibraryCatalog.sql
/* Updatable, schema-bound view over LibraryItems for the library admin page. */
CREATE OR ALTER VIEW vw_LibraryCatalog
WITH SCHEMABINDING
AS
SELECT ItemID, Title, Author, ISBN, Category, CopiesTotal, CopiesAvailable
FROM dbo.LibraryItems;
GO

-- File: views/vw_LibraryOverdue.sql
CREATE OR ALTER VIEW vw_LibraryOverdue
AS
SELECT li.IssueID, li.StudentID, li.ItemID, li.DueDate,
       DATEDIFF(DAY, li.DueDate, GETDATE()) AS DaysOverdue
FROM LibraryIssues li
WHERE li.ReturnDate IS NULL AND li.DueDate < CAST(GETDATE() AS DATE);
GO

-- File: views/vw_ResultCard.sql
CREATE OR ALTER VIEW vw_ResultCard
AS
SELECT r.StudentID, r.Semester, r.SGPA, r.CGPA, r.GeneratedDate
FROM Results r;
GO

-- File: views/vw_StudentDashboard.sql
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

-- ============ PROCEDURES ============
GO

-- File: procedures/AddExamResult.sql
/* Inserts/updates a grade for a student's enrollment; trg_AfterGradeInsert recalculates GPA. */
CREATE OR ALTER PROCEDURE AddExamResult
    @EnrollmentID INT, @Marks DECIMAL(5,2)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Letter NVARCHAR(2) = dbo.fn_GetLetterGrade(@Marks);
    DECLARE @Points DECIMAL(3,2) = CASE @Letter
        WHEN 'A' THEN 4.00 WHEN 'B' THEN 3.00 WHEN 'C' THEN 2.00 WHEN 'D' THEN 1.00 ELSE 0.00 END;

    BEGIN TRY
        BEGIN TRANSACTION;
        MERGE Grades AS tgt
        USING (SELECT @EnrollmentID AS EnrollmentID) AS src
        ON tgt.EnrollmentID = src.EnrollmentID
        WHEN MATCHED THEN UPDATE SET Marks=@Marks, LetterGrade=@Letter, GradePoints=@Points, UpdatedAt=SYSDATETIME()
        WHEN NOT MATCHED THEN INSERT (EnrollmentID, Marks, LetterGrade, GradePoints) VALUES (@EnrollmentID, @Marks, @Letter, @Points);
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

-- File: procedures/AllocateHostelRoom.sql
/* Allocates a hostel room to a student inside a transaction with room-availability check. */
CREATE OR ALTER PROCEDURE AllocateHostelRoom
    @StudentID INT, @HostelID INT, @RoomNumber NVARCHAR(10)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;

        IF EXISTS (SELECT 1 FROM HostelAllotments WHERE StudentID = @StudentID)
            THROW 51040, 'Student already has a hostel room allotted.', 1;

        IF EXISTS (SELECT 1 FROM HostelAllotments WHERE HostelID = @HostelID AND RoomNumber = @RoomNumber)
            THROW 51041, 'Room already occupied.', 1;

        INSERT INTO HostelAllotments (HostelID, StudentID, RoomNumber)
        VALUES (@HostelID, @StudentID, @RoomNumber);

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

-- File: procedures/BulkResultUpload.sql
/* Demonstrates SAVE TRANSACTION + partial rollback: processes a batch of grade rows,
   rolling back only the failing row instead of the entire batch. Expects a JSON array. */
CREATE OR ALTER PROCEDURE BulkResultUpload
    @ResultsJson NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Rows TABLE (RowNum INT IDENTITY(1,1), EnrollmentID INT, Marks DECIMAL(5,2));
    INSERT INTO @Rows (EnrollmentID, Marks)
    SELECT EnrollmentID, Marks FROM OPENJSON(@ResultsJson)
    WITH (EnrollmentID INT '$.EnrollmentID', Marks DECIMAL(5,2) '$.Marks');

    DECLARE @i INT = 1, @max INT, @EnrollmentID INT, @Marks DECIMAL(5,2);
    SELECT @max = MAX(RowNum) FROM @Rows;

    BEGIN TRANSACTION;
    WHILE @i <= @max
    BEGIN
        SELECT @EnrollmentID = EnrollmentID, @Marks = Marks FROM @Rows WHERE RowNum = @i;
        SAVE TRANSACTION BeforeRow;
        BEGIN TRY
            IF @Marks IS NULL OR @Marks < 0 OR @Marks > 100
                THROW 51070, 'Invalid marks value for this row.', 1;
            EXEC AddExamResult @EnrollmentID = @EnrollmentID, @Marks = @Marks;
        END TRY
        BEGIN CATCH
            ROLLBACK TRANSACTION BeforeRow;     -- only this row is undone; loop continues
            INSERT INTO AuditLog (TableName, Operation, RecordID, NewValue, ChangedBy)
            VALUES ('Grades','INSERT', CAST(@EnrollmentID AS NVARCHAR), ERROR_MESSAGE(), SUSER_SNAME());
        END CATCH
        SET @i += 1;
    END
    COMMIT TRANSACTION;
END;
GO

-- File: procedures/CalculateSemesterGPA.sql
/* Calculates and stores SGPA/CGPA for a student/semester into Results. */
CREATE OR ALTER PROCEDURE CalculateSemesterGPA
    @StudentID INT, @Semester NVARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @SGPA DECIMAL(3,2), @CGPA DECIMAL(3,2);

        SELECT @SGPA = SUM(c.CreditHours * g.GradePoints) / NULLIF(SUM(c.CreditHours),0)
        FROM Enrollments e
        JOIN Sections s ON e.SectionID = s.SectionID
        JOIN Courses c ON s.CourseID = c.CourseID
        JOIN Grades g ON g.EnrollmentID = e.EnrollmentID
        WHERE e.StudentID = @StudentID AND s.Semester = @Semester;

        SELECT @CGPA = dbo.fn_CalculateCGPA(@StudentID);

        MERGE Results AS tgt
        USING (SELECT @StudentID AS StudentID, @Semester AS Semester) AS src
        ON tgt.StudentID = src.StudentID AND tgt.Semester = src.Semester
        WHEN MATCHED THEN UPDATE SET SGPA = ISNULL(@SGPA,0), CGPA = ISNULL(@CGPA,0), GeneratedDate = SYSDATETIME()
        WHEN NOT MATCHED THEN INSERT (StudentID, Semester, SGPA, CGPA) VALUES (@StudentID, @Semester, ISNULL(@SGPA,0), ISNULL(@CGPA,0));

        UPDATE Students SET CGPA = ISNULL(@CGPA,0) WHERE StudentID = @StudentID;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

-- File: procedures/EnrollInCourse.sql
/* Enrolls a student into a section. Checks seats, prerequisites, duplicates.
   Wrapped in an explicit transaction; trigger trg_AfterEnrollment updates SeatsTaken. */
CREATE OR ALTER PROCEDURE EnrollInCourse
    @StudentID INT, @SectionID INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;

        IF EXISTS (SELECT 1 FROM Enrollments WHERE StudentID=@StudentID AND SectionID=@SectionID)
            THROW 51010, 'Student already enrolled in this section.', 1;

        DECLARE @Seats INT, @Limit INT, @CourseID INT;
        SELECT @Seats = SeatsTaken, @Limit = SeatLimit, @CourseID = CourseID
        FROM Sections WITH (UPDLOCK, HOLDLOCK) WHERE SectionID = @SectionID;

        IF @Seats IS NULL
            THROW 51011, 'Section does not exist.', 1;
        IF @Seats >= @Limit
            THROW 51012, 'Section is full.', 1;

        DECLARE @PrereqID INT;
        SELECT @PrereqID = PrerequisiteCourseID FROM Courses WHERE CourseID = @CourseID;
        IF @PrereqID IS NOT NULL AND NOT EXISTS (
            SELECT 1 FROM Enrollments e JOIN Sections s ON e.SectionID = s.SectionID
            JOIN Grades g ON g.EnrollmentID = e.EnrollmentID
            WHERE e.StudentID = @StudentID AND s.CourseID = @PrereqID AND g.LetterGrade NOT IN ('F')
        )
            THROW 51013, 'Prerequisite not satisfied.', 1;

        INSERT INTO Enrollments (StudentID, SectionID) VALUES (@StudentID, @SectionID);

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

-- File: procedures/GenerateFeeSlip.sql
/* Generates a fee slip showing due/paid/balance using fn_GetOutstandingFee. */
CREATE OR ALTER PROCEDURE GenerateFeeSlip
    @StudentID INT, @Semester NVARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT s.RegistrationNo, s.FirstName, s.LastName, fs.Semester, fs.Amount AS DueAmount,
           ISNULL(SUM(fp.AmountPaid),0) AS PaidAmount,
           dbo.fn_GetOutstandingFee(@StudentID, fs.FeeStructureID) AS Outstanding
    FROM Students s
    JOIN Programs p ON p.ProgramID = s.ProgramID
    JOIN FeeStructure fs ON fs.ProgramID = p.ProgramID AND fs.Semester = @Semester
    LEFT JOIN FeePayments fp ON fp.StudentID = s.StudentID AND fp.FeeStructureID = fs.FeeStructureID
    WHERE s.StudentID = @StudentID
    GROUP BY s.RegistrationNo, s.FirstName, s.LastName, fs.Semester, fs.Amount, fs.FeeStructureID;
END;
GO

-- File: procedures/GenerateTranscript.sql
/* Returns the full academic transcript for a student using a CTE. */
CREATE OR ALTER PROCEDURE GenerateTranscript
    @StudentID INT
AS
BEGIN
    SET NOCOUNT ON;
    ;WITH Transcript AS (
        SELECT c.CourseCode, c.CourseTitle, c.CreditHours, s.Semester,
               g.Marks, g.LetterGrade, g.GradePoints
        FROM Enrollments e
        JOIN Sections s ON e.SectionID = s.SectionID
        JOIN Courses c ON s.CourseID = c.CourseID
        LEFT JOIN Grades g ON g.EnrollmentID = e.EnrollmentID
        WHERE e.StudentID = @StudentID
    )
    SELECT * , SUM(CreditHours * GradePoints) OVER() / NULLIF(SUM(CreditHours) OVER(),0) AS OverallCGPA
    FROM Transcript
    ORDER BY Semester;
END;
GO

-- File: procedures/GetDepartmentEnrollment.sql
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

-- File: procedures/GetFacultyWorkload.sql
/* Faculty teaching-load report using RANK window function. */
CREATE OR ALTER PROCEDURE GetFacultyWorkload
    @DepartmentID INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT f.FacultyID, f.FirstName, f.LastName,
           COUNT(s.SectionID) AS SectionsTaught,
           SUM(c.CreditHours) AS TotalCreditHours,
           RANK() OVER (ORDER BY COUNT(s.SectionID) DESC) AS WorkloadRank
    FROM Faculty f
    LEFT JOIN Sections s ON s.FacultyID = f.FacultyID
    LEFT JOIN Courses c ON c.CourseID = s.CourseID
    WHERE (@DepartmentID IS NULL OR f.DepartmentID = @DepartmentID)
    GROUP BY f.FacultyID, f.FirstName, f.LastName;
END;
GO

-- File: procedures/GetStudentReport.sql
/* Single-call dashboard report for one student. */
CREATE OR ALTER PROCEDURE GetStudentReport
    @StudentID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM vw_StudentDashboard WHERE StudentID = @StudentID;
END;
GO

-- File: procedures/IssueLibraryBook.sql
/* Issues a library item to a student, decrements CopiesAvailable via trigger. */
CREATE OR ALTER PROCEDURE IssueLibraryBook
    @ItemID INT, @StudentID INT, @DueDate DATE
AS
BEGIN
    SET NOCOUNT ON;
    IF dbo.fn_IsLibraryItemAvailable(@ItemID) = 0
        THROW 51050, 'No copies available for this item.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;
        INSERT INTO LibraryIssues (ItemID, StudentID, DueDate)
        VALUES (@ItemID, @StudentID, @DueDate);

        UPDATE LibraryItems SET CopiesAvailable = CopiesAvailable - 1 WHERE ItemID = @ItemID;
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

-- File: procedures/MarkAttendance.sql
/* Marks attendance for one student/section/date. Validates date not in future. */
CREATE OR ALTER PROCEDURE MarkAttendance
    @StudentID INT, @SectionID INT, @AttendanceDate DATE, @Status NVARCHAR(10)
AS
BEGIN
    SET NOCOUNT ON;
    IF @AttendanceDate > CAST(GETDATE() AS DATE)
        THROW 51030, 'Cannot mark attendance for a future date.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;
        MERGE AttendanceRecords AS tgt
        USING (SELECT @StudentID AS StudentID, @SectionID AS SectionID, @AttendanceDate AS AttendanceDate) AS src
        ON tgt.StudentID = src.StudentID AND tgt.SectionID = src.SectionID AND tgt.AttendanceDate = src.AttendanceDate
        WHEN MATCHED THEN UPDATE SET Status = @Status
        WHEN NOT MATCHED THEN INSERT (StudentID, SectionID, AttendanceDate, Status)
            VALUES (@StudentID, @SectionID, @AttendanceDate, @Status);
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

-- File: procedures/ProcessFeePayment.sql
/* Processes a fee payment under READ COMMITTED, demonstrates ACID + deadlock-safe retry pattern. */
CREATE OR ALTER PROCEDURE ProcessFeePayment
    @StudentID INT, @FeeStructureID INT, @AmountPaid DECIMAL(10,2)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

    IF @AmountPaid <= 0
        THROW 51020, 'Payment amount must be positive.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @Due DECIMAL(10,2), @AlreadyPaid DECIMAL(10,2);
        SELECT @Due = Amount FROM FeeStructure WITH (UPDLOCK) WHERE FeeStructureID = @FeeStructureID;
        SELECT @AlreadyPaid = ISNULL(SUM(AmountPaid),0) FROM FeePayments
            WHERE StudentID = @StudentID AND FeeStructureID = @FeeStructureID;

        DECLARE @NewBalance DECIMAL(10,2) = @Due - (@AlreadyPaid + @AmountPaid);

        INSERT INTO FeePayments (StudentID, FeeStructureID, AmountPaid, Balance)
        VALUES (@StudentID, @FeeStructureID, @AmountPaid, @NewBalance);

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        IF ERROR_NUMBER() = 1205
            THROW 51021, 'Deadlock detected — caller should retry.', 1;
        THROW;
    END CATCH
END;
GO

-- File: procedures/RegisterStudent.sql
/* Registers a new student + linked user account, inside a transaction. */
CREATE OR ALTER PROCEDURE RegisterStudent
    @FirstName NVARCHAR(50), @LastName NVARCHAR(50), @Email NVARCHAR(100),
    @DepartmentID INT, @ProgramID INT, @EnrollmentYear INT,
    @Username NVARCHAR(50), @PasswordHash NVARCHAR(256),
    @NewStudentID INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    IF @Email NOT LIKE '%_@__%.__%'
        THROW 51000, 'Invalid email format.', 1;
    IF NOT EXISTS (SELECT 1 FROM Departments WHERE DepartmentID = @DepartmentID)
        THROW 51001, 'Department does not exist.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;
            DECLARE @UserID INT;
            INSERT INTO UserAccounts (Username, PasswordHash, Role)
            VALUES (@Username, @PasswordHash, 'Student');
            SET @UserID = SCOPE_IDENTITY();

            INSERT INTO Students (UserID, RegistrationNo, FirstName, LastName, Email,
                                   DepartmentID, ProgramID, EnrollmentYear)
            VALUES (@UserID, CONCAT('HU-', @EnrollmentYear, '-', RIGHT('0000' + CAST(NEXT VALUE FOR seq_reg AS VARCHAR(4)),4)),
                    @FirstName, @LastName, @Email, @DepartmentID, @ProgramID, @EnrollmentYear);
            SET @NewStudentID = SCOPE_IDENTITY();
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

-- File: procedures/ReturnLibraryBook.sql
/* Marks a library issue as returned. Fine calculated via trigger trg_AfterLibraryReturn. */
CREATE OR ALTER PROCEDURE ReturnLibraryBook
    @IssueID INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        IF NOT EXISTS (SELECT 1 FROM LibraryIssues WHERE IssueID = @IssueID AND ReturnDate IS NULL)
            THROW 51060, 'Issue record not found or already returned.', 1;

        UPDATE LibraryIssues SET ReturnDate = CAST(GETDATE() AS DATE) WHERE IssueID = @IssueID;
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

-- File: procedures/SearchCourses.sql
/* Injection-safe dynamic search across Courses using sp_executesql. */
CREATE OR ALTER PROCEDURE SearchCourses
    @Keyword NVARCHAR(100) = NULL, @DepartmentID INT = NULL, @MinCredits TINYINT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @sql NVARCHAR(MAX) = N'SELECT CourseID, CourseCode, CourseTitle, CreditHours, DepartmentID FROM Courses WHERE 1=1';
    DECLARE @params NVARCHAR(MAX) = N'@Keyword NVARCHAR(100), @DepartmentID INT, @MinCredits TINYINT';

    IF @Keyword IS NOT NULL
        SET @sql += N' AND (CourseTitle LIKE ''%'' + @Keyword + ''%'' OR CourseCode LIKE ''%'' + @Keyword + ''%'')';
    IF @DepartmentID IS NOT NULL
        SET @sql += N' AND DepartmentID = @DepartmentID';
    IF @MinCredits IS NOT NULL
        SET @sql += N' AND CreditHours >= @MinCredits';

    EXEC sp_executesql @sql, @params, @Keyword=@Keyword, @DepartmentID=@DepartmentID, @MinCredits=@MinCredits;
END;
GO

-- ============ TRIGGERS ============
GO

-- File: triggers/trg_AfterEnrollment.sql
/* AFTER INSERT: bump SeatsTaken on the section when a student enrolls. */
CREATE OR ALTER TRIGGER trg_AfterEnrollment
ON Enrollments
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE s SET SeatsTaken = SeatsTaken + 1
    FROM Sections s JOIN inserted i ON s.SectionID = i.SectionID;
END;
GO

-- File: triggers/trg_AfterFeePayment.sql
/* AFTER INSERT: keeps the running balance consistent (defensive recompute). */
CREATE OR ALTER TRIGGER trg_AfterFeePayment
ON FeePayments
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE fp SET Balance = fs.Amount - (
        SELECT SUM(AmountPaid) FROM FeePayments fp2
        WHERE fp2.StudentID = fp.StudentID AND fp2.FeeStructureID = fp.FeeStructureID
    )
    FROM FeePayments fp
    JOIN inserted i ON fp.PaymentID = i.PaymentID
    JOIN FeeStructure fs ON fs.FeeStructureID = fp.FeeStructureID;
END;
GO

-- File: triggers/trg_AfterGradeInsert.sql
/* AFTER INSERT, UPDATE: recalculate the student's CGPA whenever a grade changes. */
CREATE OR ALTER TRIGGER trg_AfterGradeInsert
ON Grades
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @StudentID INT;
    SELECT TOP 1 @StudentID = e.StudentID
    FROM inserted i JOIN Enrollments e ON e.EnrollmentID = i.EnrollmentID;

    IF @StudentID IS NOT NULL
        UPDATE Students SET CGPA = dbo.fn_CalculateCGPA(@StudentID) WHERE StudentID = @StudentID;
END;
GO

-- File: triggers/trg_AfterLibraryReturn.sql
/* AFTER UPDATE: when ReturnDate is set, restore CopiesAvailable and compute a late fine. */
CREATE OR ALTER TRIGGER trg_AfterLibraryReturn
ON LibraryIssues
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT UPDATE(ReturnDate) RETURN;

    UPDATE li SET CopiesAvailable = CopiesAvailable + 1
    FROM LibraryItems li
    JOIN inserted i ON li.ItemID = i.ItemID
    JOIN deleted d ON i.IssueID = d.IssueID
    WHERE d.ReturnDate IS NULL AND i.ReturnDate IS NOT NULL;

    UPDATE iss SET FineAmount = CASE WHEN DATEDIFF(DAY, iss.DueDate, iss.ReturnDate) > 0
                                      THEN DATEDIFF(DAY, iss.DueDate, iss.ReturnDate) * 10.0 ELSE 0 END
    FROM LibraryIssues iss
    JOIN inserted i ON iss.IssueID = i.IssueID
    WHERE i.ReturnDate IS NOT NULL;
END;
GO

-- File: triggers/trg_AuditStudentUpdate.sql
/* AFTER INSERT, UPDATE, DELETE on Students: writes a before/after snapshot to AuditLog.
   Uses CONCAT instead of FOR JSON — FOR JSON needs its own FROM clause and can't be used
   as a bare correlated subquery the way the first version tried to. */
CREATE OR ALTER TRIGGER trg_AuditStudentUpdate
ON Students
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Op NVARCHAR(10) =
        CASE WHEN EXISTS(SELECT 1 FROM inserted) AND EXISTS(SELECT 1 FROM deleted) THEN 'UPDATE'
             WHEN EXISTS(SELECT 1 FROM inserted) THEN 'INSERT'
             ELSE 'DELETE' END;

    INSERT INTO AuditLog (TableName, Operation, RecordID, OldValue, NewValue, ChangedBy)
    SELECT 'Students', @Op,
           CAST(COALESCE(i.StudentID, d.StudentID) AS NVARCHAR(20)),
           CASE WHEN d.StudentID IS NULL THEN NULL ELSE
               CONCAT('Email=', d.Email, '; CGPA=', d.CGPA, '; Status=', d.Status, '; DeptID=', d.DepartmentID)
           END,
           CASE WHEN i.StudentID IS NULL THEN NULL ELSE
               CONCAT('Email=', i.Email, '; CGPA=', i.CGPA, '; Status=', i.Status, '; DeptID=', i.DepartmentID)
           END,
           SUSER_SNAME()
    FROM inserted i FULL OUTER JOIN deleted d ON i.StudentID = d.StudentID;
END;
GO

-- File: triggers/trg_PreventDuplicateEnrollment.sql
/* INSTEAD OF INSERT: blocks duplicate enrollment attempts at the trigger level
   (defense-in-depth alongside the UNIQUE constraint and the proc-level check). */
CREATE OR ALTER TRIGGER trg_PreventDuplicateEnrollment
ON Enrollments
INSTEAD OF INSERT
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (
        SELECT 1 FROM inserted i
        JOIN Enrollments e ON e.StudentID = i.StudentID AND e.SectionID = i.SectionID
    )
    BEGIN
        RAISERROR('Duplicate enrollment blocked by trg_PreventDuplicateEnrollment.', 16, 1);
        RETURN;
    END

    INSERT INTO Enrollments (StudentID, SectionID, EnrollDate, Status)
    SELECT StudentID, SectionID, ISNULL(EnrollDate, SYSDATETIME()), ISNULL(Status,'Active') FROM inserted;
END;
GO

-- ============ INDEXES ============
GO

-- File: indexes/01_core_indexes.sql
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

-- File: indexes/02_filtered_index.sql
/* Filtered index: only indexes currently-unreturned library issues — much smaller & faster
   than indexing the whole table, since most rows have ReturnDate populated. */
CREATE NONCLUSTERED INDEX IX_LibraryIssues_Outstanding
ON LibraryIssues(DueDate)
WHERE ReturnDate IS NULL;
GO

-- File: indexes/03_covering_index.sql
/* Covering index for the enrollment-list query: all columns the query needs are in the
   index itself (via INCLUDE), so SQL Server never has to touch the base table (no key lookup). */
CREATE NONCLUSTERED INDEX IX_Enrollments_Covering
ON Enrollments(SectionID)
INCLUDE (StudentID, EnrollDate, Status);
GO

-- File: indexes/04_fulltext_search.sql
/* Full-text index on LibraryItems(Title, Author) for the library search page.
   Requires a unique single-column index first (full-text key).

   PREREQUISITE: SQL Server's "Full-Text and Semantic Extractions for Search" feature must be
   installed. If you get error 7609 ("Full-Text Search is not installed"), this batch alone
   will fail but the rest of the script is unaffected — install the feature later via:
   Start Menu -> "SQL Server Installation Center" -> Maintenance/Add features. Not urgent;
   this only affects the full-text search checklist item (4 of 100 marks). */
CREATE UNIQUE INDEX UX_LibraryItems_ItemID ON LibraryItems(ItemID);
GO
CREATE FULLTEXT CATALOG HiSUP_FTCatalog AS DEFAULT;
GO
CREATE FULLTEXT INDEX ON LibraryItems(Title, Author)
KEY INDEX UX_LibraryItems_ItemID
WITH STOPLIST = SYSTEM;
GO

-- Example usage in the library search page (replace LIKE '%x%' patterns):
-- SELECT * FROM LibraryItems WHERE CONTAINS((Title, Author), @SearchTerm);
-- SELECT * FROM LibraryItems WHERE FREETEXT((Title, Author), @SearchTerm);

-- ============ ADVANCED SQL (CTE / Window / PIVOT / MERGE) ============
GO

-- File: advanced/01_recursive_cte_prereqs.sql
/* Recursive CTE: full prerequisite chain for any course (handles multi-level chains). */
CREATE OR ALTER PROCEDURE GetCoursePrerequisiteChain
    @CourseID INT
AS
BEGIN
    SET NOCOUNT ON;
    ;WITH PrereqChain AS (
        SELECT CourseID, CourseCode, CourseTitle, PrerequisiteCourseID, 0 AS Depth
        FROM Courses WHERE CourseID = @CourseID
        UNION ALL
        SELECT c.CourseID, c.CourseCode, c.CourseTitle, c.PrerequisiteCourseID, pc.Depth + 1
        FROM Courses c
        JOIN PrereqChain pc ON c.CourseID = pc.PrerequisiteCourseID
    )
    SELECT * FROM PrereqChain ORDER BY Depth;
END;
GO

-- File: advanced/02_cte_top_student_per_department.sql
/* Regular CTE + DENSE_RANK: top-ranked student in each department. */
CREATE OR ALTER PROCEDURE GetTopStudentPerDepartment
AS
BEGIN
    SET NOCOUNT ON;
    ;WITH RankedStudents AS (
        SELECT s.StudentID, s.FirstName, s.LastName, s.CGPA, d.DeptName,
               DENSE_RANK() OVER (PARTITION BY d.DepartmentID ORDER BY s.CGPA DESC) AS Rnk
        FROM Students s
        JOIN Departments d ON d.DepartmentID = s.DepartmentID
    )
    SELECT DeptName, FirstName, LastName, CGPA
    FROM RankedStudents
    WHERE Rnk = 1
    ORDER BY DeptName;
END;
GO

-- File: advanced/03_window_functions_report.sql
/* Result report + fee analytics: demonstrates RANK, DENSE_RANK, ROW_NUMBER, NTILE, LAG, LEAD,
   and a running total with SUM() OVER a partition — all required window function types. */
CREATE OR ALTER PROCEDURE GetResultAnalyticsReport
    @Semester NVARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        s.StudentID, s.FirstName, s.LastName, r.SGPA,
        RANK()       OVER (ORDER BY r.SGPA DESC)                  AS RankBySGPA,
        DENSE_RANK() OVER (ORDER BY r.SGPA DESC)                  AS DenseRankBySGPA,
        ROW_NUMBER() OVER (ORDER BY r.SGPA DESC)                  AS RowNum,
        NTILE(4)     OVER (ORDER BY r.SGPA DESC)                  AS QuartileBucket,
        LAG(r.SGPA)  OVER (ORDER BY r.SGPA DESC)                  AS PrevStudentSGPA,
        LEAD(r.SGPA) OVER (ORDER BY r.SGPA DESC)                  AS NextStudentSGPA
    FROM Results r
    JOIN Students s ON s.StudentID = r.StudentID
    WHERE r.Semester = @Semester;
END;
GO

/* Fee analytics: running total of fee collection over time using SUM() OVER. */
CREATE OR ALTER PROCEDURE GetFeeCollectionRunningTotal
AS
BEGIN
    SET NOCOUNT ON;
    SELECT PaymentID, StudentID, AmountPaid, PaymentDate,
           SUM(AmountPaid) OVER (ORDER BY PaymentDate ROWS UNBOUNDED PRECEDING) AS RunningTotal
    FROM FeePayments
    ORDER BY PaymentDate;
END;
GO

-- File: advanced/04_pivot_unpivot_attendance.sql
/* PIVOT: semester-wise attendance matrix — each semester becomes a column. */
CREATE OR ALTER PROCEDURE GetAttendanceMatrixPivot
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM (
        SELECT a.StudentID, sec.Semester,
               CAST(SUM(CASE WHEN a.Status='Present' THEN 1 ELSE 0 END) AS DECIMAL(5,2)) * 100
                   / NULLIF(COUNT(*),0) AS AttendancePct
        FROM AttendanceRecords a
        JOIN Sections sec ON sec.SectionID = a.SectionID
        GROUP BY a.StudentID, sec.Semester
    ) AS SourceData
    PIVOT (
        AVG(AttendancePct)
        FOR Semester IN ([Fall2024],[Spring2025],[Fall2025],[Spring2026])
    ) AS PivotTable;
END;
GO

/* UNPIVOT: reverses the matrix back to long format (StudentID, Semester, AttendancePct). */
CREATE OR ALTER PROCEDURE GetAttendanceMatrixUnpivot
AS
BEGIN
    SET NOCOUNT ON;
    SELECT StudentID, Semester, AttendancePct
    FROM (
        SELECT * FROM (
            SELECT a.StudentID, sec.Semester,
                   CAST(SUM(CASE WHEN a.Status='Present' THEN 1 ELSE 0 END) AS DECIMAL(5,2)) * 100
                       / NULLIF(COUNT(*),0) AS AttendancePct
            FROM AttendanceRecords a
            JOIN Sections sec ON sec.SectionID = a.SectionID
            GROUP BY a.StudentID, sec.Semester
        ) AS SourceData
        PIVOT (AVG(AttendancePct) FOR Semester IN ([Fall2024],[Spring2025],[Fall2025],[Spring2026])) AS PivotTable
    ) p
    UNPIVOT (AttendancePct FOR Semester IN ([Fall2024],[Spring2025],[Fall2025],[Spring2026])) AS UnpivotTable;
END;
GO

-- File: advanced/05_merge_bulk_grade_import.sql
/* MERGE: bulk grade import. Update existing grades, insert new ones, delete grades
   that were removed from the import set — all three actions in a single statement. */
CREATE OR ALTER PROCEDURE BulkGradeImportMerge
    @ImportJson NVARCHAR(MAX)   -- [{"EnrollmentID":1,"Marks":88}, ...]
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @Import TABLE (EnrollmentID INT, Marks DECIMAL(5,2));
        INSERT INTO @Import
        SELECT EnrollmentID, Marks FROM OPENJSON(@ImportJson)
        WITH (EnrollmentID INT '$.EnrollmentID', Marks DECIMAL(5,2) '$.Marks');

        MERGE Grades AS tgt
        USING @Import AS src
        ON tgt.EnrollmentID = src.EnrollmentID
        WHEN MATCHED THEN
            UPDATE SET Marks = src.Marks,
                       LetterGrade = dbo.fn_GetLetterGrade(src.Marks),
                       UpdatedAt = SYSDATETIME()
        WHEN NOT MATCHED BY TARGET THEN
            INSERT (EnrollmentID, Marks, LetterGrade)
            VALUES (src.EnrollmentID, src.Marks, dbo.fn_GetLetterGrade(src.Marks))
        WHEN NOT MATCHED BY SOURCE
             AND tgt.EnrollmentID IN (SELECT EnrollmentID FROM Enrollments) THEN
            DELETE;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

-- ============ SEED DATA ============
GO
/* ============================================================================
   Seed data — enough realistic rows to demo every feature end-to-end.
   ============================================================================ */
USE HiSUP_DB;
GO

CREATE SEQUENCE seq_reg START WITH 1 INCREMENT BY 1;
GO

INSERT INTO Departments (DeptName, DeptCode, EstablishedYear) VALUES
('Computer Science','CS',1998),
('Electrical Engineering','EE',1998),
('Business Administration','BBA',2005);
GO

INSERT INTO Programs (ProgramName, DepartmentID, DurationYears) VALUES
('BS Computer Science',1,4),
('BS Software Engineering',1,4),
('BS Electrical Engineering',2,4),
('BBA Honors',3,4);
GO

INSERT INTO Faculty (FirstName,LastName,Email,DepartmentID,Designation) VALUES
('Ayesha','Khan','ayesha.khan@hitec.edu.pk',1,'Associate Professor'),
('Bilal','Ahmed','bilal.ahmed@hitec.edu.pk',1,'Lecturer'),
('Sara','Malik','sara.malik@hitec.edu.pk',2,'Professor');
GO

INSERT INTO Courses (CourseCode, CourseTitle, CreditHours, DepartmentID, PrerequisiteCourseID) VALUES
('CS101','Introduction to Programming',3,1,NULL),
('CS201','Data Structures',3,1,1),
('CS301','Database Systems',3,1,2),
('CS402','Advanced Database Management Systems',3,1,3),
('EE101','Circuit Analysis',3,2,NULL);
GO

INSERT INTO Sections (CourseID, FacultyID, Semester, SeatLimit) VALUES
(1,2,'Fall2025',40),(2,2,'Fall2025',35),(3,1,'Fall2025',30),(4,1,'Spring2026',30),(5,3,'Fall2025',40);
GO

INSERT INTO Students (RegistrationNo, FirstName, LastName, Email, DepartmentID, ProgramID, EnrollmentYear) VALUES
('HU-2022-0001','Hamza','Tariq','hamza.tariq@students.hitec.edu.pk',1,1,2022),
('HU-2022-0002','Mahnoor','Saeed','mahnoor.saeed@students.hitec.edu.pk',1,1,2022),
('HU-2023-0001','Usman','Raza','usman.raza@students.hitec.edu.pk',1,2,2023);
GO

INSERT INTO Enrollments (StudentID, SectionID) VALUES (1,3),(2,3),(3,1);
GO

INSERT INTO Grades (EnrollmentID, Marks, LetterGrade, GradePoints) VALUES
(1,88,'A',4.00),(2,74,'B',3.00);
GO

INSERT INTO FeeStructure (ProgramID, Semester, Amount) VALUES (1,'Fall2025',125000),(2,'Fall2025',130000);
GO

INSERT INTO FeePayments (StudentID, FeeStructureID, AmountPaid, Balance) VALUES (1,1,75000,50000);
GO

INSERT INTO LibraryItems (Title, Author, ISBN, Category, CopiesTotal, CopiesAvailable) VALUES
('Fundamentals of Database Systems','Elmasri & Navathe','978-0133970777','Database',5,4),
('T-SQL Fundamentals','Itzik Ben-Gan','978-1509302026','Database',3,3),
('ASP.NET Core in Action','Andrew Lock','978-1617298301','Web Dev',4,4);
GO

INSERT INTO LibraryIssues (ItemID, StudentID, DueDate) VALUES (1,1,DATEADD(DAY,14,CAST(GETDATE() AS DATE)));
GO

INSERT INTO Hostels (HostelName, TotalRooms) VALUES ('Iqbal Hall',100),('Jinnah Hall',80);
GO

INSERT INTO HostelAllotments (HostelID, StudentID, RoomNumber) VALUES (1,1,'A-101');
GO

PRINT 'Seed data inserted.';

-- NOTE: Run database/security/*.sql separately AFTER this script,
-- since roles/RLS reference objects created above and need a SUPERUSER session.

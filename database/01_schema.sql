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
        REFERENCES Departments(DepartmentID) ON DELETE CASCADE ON UPDATE CASCADE,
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
        REFERENCES UserAccounts(UserID) ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT FK_Students_Departments FOREIGN KEY (DepartmentID)
        REFERENCES Departments(DepartmentID) ON DELETE NO ACTION ON UPDATE CASCADE,
    CONSTRAINT FK_Students_Programs FOREIGN KEY (ProgramID)
        REFERENCES Programs(ProgramID) ON DELETE NO ACTION ON UPDATE CASCADE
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
        REFERENCES UserAccounts(UserID) ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT FK_Faculty_Departments FOREIGN KEY (DepartmentID)
        REFERENCES Departments(DepartmentID) ON DELETE NO ACTION ON UPDATE CASCADE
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
        REFERENCES UserAccounts(UserID) ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT FK_Staff_Departments FOREIGN KEY (DepartmentID)
        REFERENCES Departments(DepartmentID) ON DELETE SET NULL ON UPDATE CASCADE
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
        REFERENCES Departments(DepartmentID) ON DELETE NO ACTION ON UPDATE CASCADE,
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
        REFERENCES Courses(CourseID) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT FK_Sections_Faculty FOREIGN KEY (FacultyID)
        REFERENCES Faculty(FacultyID) ON DELETE NO ACTION ON UPDATE CASCADE,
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
        REFERENCES Students(StudentID) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT FK_Enroll_Sections FOREIGN KEY (SectionID)
        REFERENCES Sections(SectionID) ON DELETE CASCADE ON UPDATE CASCADE,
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
        REFERENCES Enrollments(EnrollmentID) ON DELETE CASCADE ON UPDATE CASCADE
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
        REFERENCES Students(StudentID) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT FK_Attendance_Sections FOREIGN KEY (SectionID)
        REFERENCES Sections(SectionID) ON DELETE CASCADE ON UPDATE CASCADE,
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
        REFERENCES Programs(ProgramID) ON DELETE CASCADE ON UPDATE CASCADE,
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
        REFERENCES Students(StudentID) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT FK_FeePayments_FeeStructure FOREIGN KEY (FeeStructureID)
        REFERENCES FeeStructure(FeeStructureID) ON DELETE NO ACTION ON UPDATE CASCADE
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
        REFERENCES LibraryItems(ItemID) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT FK_LibIssues_Students FOREIGN KEY (StudentID)
        REFERENCES Students(StudentID) ON DELETE CASCADE ON UPDATE CASCADE,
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
        REFERENCES Hostels(HostelID) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT FK_HostelAllot_Students FOREIGN KEY (StudentID)
        REFERENCES Students(StudentID) ON DELETE CASCADE ON UPDATE CASCADE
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
        REFERENCES Sections(SectionID) ON DELETE CASCADE ON UPDATE CASCADE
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
        REFERENCES Students(StudentID) ON DELETE CASCADE ON UPDATE CASCADE,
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

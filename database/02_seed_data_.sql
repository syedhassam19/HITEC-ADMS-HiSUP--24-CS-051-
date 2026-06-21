/* ============================================================================
   Seed data — enough realistic rows to demo every feature end-to-end.
   Every insert is guarded so this script is SAFE TO RUN MULTIPLE TIMES
   without "duplicate key" errors.
   ============================================================================ */
USE HiSUP_DB;
GO

IF NOT EXISTS (SELECT 1 FROM sys.sequences WHERE name = 'seq_reg')
    CREATE SEQUENCE seq_reg START WITH 1 INCREMENT BY 1;
GO

IF NOT EXISTS (SELECT 1 FROM Departments WHERE DeptCode = 'CS')
INSERT INTO Departments (DeptName, DeptCode, EstablishedYear) VALUES
('Computer Science','CS',1998),
('Electrical Engineering','EE',1998),
('Business Administration','BBA',2005);
GO

IF NOT EXISTS (SELECT 1 FROM Programs WHERE ProgramName = 'BS Computer Science')
INSERT INTO Programs (ProgramName, DepartmentID, DurationYears) VALUES
('BS Computer Science',1,4),
('BS Software Engineering',1,4),
('BS Electrical Engineering',2,4),
('BBA Honors',3,4);
GO

IF NOT EXISTS (SELECT 1 FROM Faculty WHERE Email = 'ayesha.khan@hitec.edu.pk')
INSERT INTO Faculty (FirstName,LastName,Email,DepartmentID,Designation) VALUES
('Ayesha','Khan','ayesha.khan@hitec.edu.pk',1,'Associate Professor'),
('Bilal','Ahmed','bilal.ahmed@hitec.edu.pk',1,'Lecturer'),
('Sara','Malik','sara.malik@hitec.edu.pk',2,'Professor');
GO

IF NOT EXISTS (SELECT 1 FROM Courses WHERE CourseCode = 'CS101')
INSERT INTO Courses (CourseCode, CourseTitle, CreditHours, DepartmentID, PrerequisiteCourseID) VALUES
('CS101','Introduction to Programming',3,1,NULL),
('CS201','Data Structures',3,1,1),
('CS301','Database Systems',3,1,2),
('CS402','Advanced Database Management Systems',3,1,3),
('EE101','Circuit Analysis',3,2,NULL);
GO

IF NOT EXISTS (SELECT 1 FROM Sections WHERE Semester = 'Fall2025' AND CourseID = 1)
INSERT INTO Sections (CourseID, FacultyID, Semester, SeatLimit) VALUES
(1,2,'Fall2025',40),(2,2,'Fall2025',35),(3,1,'Fall2025',30),(4,1,'Spring2026',30),(5,3,'Fall2025',40);
GO

IF NOT EXISTS (SELECT 1 FROM Students WHERE RegistrationNo = 'HU-2022-0001')
INSERT INTO Students (RegistrationNo, FirstName, LastName, Email, DepartmentID, ProgramID, EnrollmentYear) VALUES
('HU-2022-0001','Hamza','Tariq','hamza.tariq@students.hitec.edu.pk',1,1,2022),
('HU-2022-0002','Mahnoor','Saeed','mahnoor.saeed@students.hitec.edu.pk',1,1,2022),
('HU-2023-0001','Usman','Raza','usman.raza@students.hitec.edu.pk',1,2,2023);
GO

IF NOT EXISTS (SELECT 1 FROM Enrollments WHERE StudentID = 1 AND SectionID = 3)
INSERT INTO Enrollments (StudentID, SectionID) VALUES (1,3),(2,3),(3,1);
GO

IF NOT EXISTS (SELECT 1 FROM Grades WHERE EnrollmentID = 1)
INSERT INTO Grades (EnrollmentID, Marks, LetterGrade, GradePoints) VALUES
(1,88,'A',4.00),(2,74,'B',3.00);
GO

IF NOT EXISTS (SELECT 1 FROM FeeStructure WHERE ProgramID = 1 AND Semester = 'Fall2025')
INSERT INTO FeeStructure (ProgramID, Semester, Amount) VALUES (1,'Fall2025',125000),(2,'Fall2025',130000);
GO

IF NOT EXISTS (SELECT 1 FROM FeePayments WHERE StudentID = 1 AND FeeStructureID = 1)
INSERT INTO FeePayments (StudentID, FeeStructureID, AmountPaid, Balance) VALUES (1,1,75000,50000);
GO

IF NOT EXISTS (SELECT 1 FROM LibraryItems WHERE ISBN = '978-0133970777')
INSERT INTO LibraryItems (Title, Author, ISBN, Category, CopiesTotal, CopiesAvailable) VALUES
('Fundamentals of Database Systems','Elmasri & Navathe','978-0133970777','Database',5,4),
('T-SQL Fundamentals','Itzik Ben-Gan','978-1509302026','Database',3,3),
('ASP.NET Core in Action','Andrew Lock','978-1617298301','Web Dev',4,4);
GO

IF NOT EXISTS (SELECT 1 FROM LibraryIssues WHERE ItemID = 1 AND StudentID = 1)
INSERT INTO LibraryIssues (ItemID, StudentID, DueDate) VALUES (1,1,DATEADD(DAY,14,CAST(GETDATE() AS DATE)));
GO

IF NOT EXISTS (SELECT 1 FROM Hostels WHERE HostelName = 'Iqbal Hall')
INSERT INTO Hostels (HostelName, TotalRooms) VALUES ('Iqbal Hall',100),('Jinnah Hall',80);
GO

IF NOT EXISTS (SELECT 1 FROM HostelAllotments WHERE StudentID = 1)
INSERT INTO HostelAllotments (HostelID, StudentID, RoomNumber) VALUES (1,1,'A-101');
GO

PRINT 'Seed data inserted (or already present — safe to re-run).';
GO

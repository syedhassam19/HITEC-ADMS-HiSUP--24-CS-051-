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

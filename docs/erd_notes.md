# ER Diagram — dbdiagram.io source

Paste this into https://dbdiagram.io (new diagram) to generate the visual ERD, then
use Export > PNG and save it as `docs/erd.png`. Takes about a minute.

```
Table Departments {
  DepartmentID int [pk, increment]
  DeptName varchar
  DeptCode varchar
  EstablishedYear int
}

Table Programs {
  ProgramID int [pk, increment]
  ProgramName varchar
  DepartmentID int [ref: > Departments.DepartmentID]
  DurationYears int
}

Table UserAccounts {
  UserID int [pk, increment]
  Username varchar
  PasswordHash varchar
  Role varchar
}

Table Students {
  StudentID int [pk, increment]
  UserID int [ref: > UserAccounts.UserID]
  RegistrationNo varchar
  FirstName varchar
  LastName varchar
  Email varchar
  DepartmentID int [ref: > Departments.DepartmentID]
  ProgramID int [ref: > Programs.ProgramID]
  CGPA decimal
}

Table Faculty {
  FacultyID int [pk, increment]
  UserID int [ref: > UserAccounts.UserID]
  FirstName varchar
  LastName varchar
  DepartmentID int [ref: > Departments.DepartmentID]
}

Table Staff {
  StaffID int [pk, increment]
  UserID int [ref: > UserAccounts.UserID]
  DepartmentID int [ref: > Departments.DepartmentID]
}

Table Courses {
  CourseID int [pk, increment]
  CourseCode varchar
  CourseTitle varchar
  CreditHours int
  DepartmentID int [ref: > Departments.DepartmentID]
  PrerequisiteCourseID int [ref: > Courses.CourseID]
}

Table Sections {
  SectionID int [pk, increment]
  CourseID int [ref: > Courses.CourseID]
  FacultyID int [ref: > Faculty.FacultyID]
  Semester varchar
  SeatLimit int
  SeatsTaken int
}

Table Enrollments {
  EnrollmentID int [pk, increment]
  StudentID int [ref: > Students.StudentID]
  SectionID int [ref: > Sections.SectionID]
  Status varchar
}

Table Grades {
  GradeID int [pk, increment]
  EnrollmentID int [ref: - Enrollments.EnrollmentID]
  Marks decimal
  LetterGrade varchar
}

Table AttendanceRecords {
  AttendanceID int [pk, increment]
  StudentID int [ref: > Students.StudentID]
  SectionID int [ref: > Sections.SectionID]
  AttendanceDate date
  Status varchar
}

Table FeeStructure {
  FeeStructureID int [pk, increment]
  ProgramID int [ref: > Programs.ProgramID]
  Semester varchar
  Amount decimal
}

Table FeePayments {
  PaymentID int [pk, increment]
  StudentID int [ref: > Students.StudentID]
  FeeStructureID int [ref: > FeeStructure.FeeStructureID]
  AmountPaid decimal
  Balance decimal
}

Table LibraryItems {
  ItemID int [pk, increment]
  Title varchar
  Author varchar
  CopiesTotal int
  CopiesAvailable int
}

Table LibraryIssues {
  IssueID int [pk, increment]
  ItemID int [ref: > LibraryItems.ItemID]
  StudentID int [ref: > Students.StudentID]
  DueDate date
  ReturnDate date
}

Table Hostels {
  HostelID int [pk, increment]
  HostelName varchar
  TotalRooms int
}

Table HostelAllotments {
  AllotmentID int [pk, increment]
  HostelID int [ref: > Hostels.HostelID]
  StudentID int [ref: - Students.StudentID]
  RoomNumber varchar
}

Table ExamSchedule {
  ExamID int [pk, increment]
  SectionID int [ref: > Sections.SectionID]
  ExamDate date
  ExamType varchar
}

Table Results {
  ResultID int [pk, increment]
  StudentID int [ref: > Students.StudentID]
  Semester varchar
  SGPA decimal
  CGPA decimal
}

Table AuditLog {
  AuditID bigint [pk, increment]
  TableName varchar
  Operation varchar
  ChangedBy varchar
  ChangedAt datetime
}
```

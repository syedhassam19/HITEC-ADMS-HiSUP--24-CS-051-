CREATE OR ALTER VIEW vw_FacultyCourseLoad
AS
SELECT f.FacultyID, f.FirstName, f.LastName, c.CourseCode, c.CourseTitle,
       sec.Semester, sec.SeatsTaken, sec.SeatLimit
FROM Faculty f
JOIN Sections sec ON sec.FacultyID = f.FacultyID
JOIN Courses c ON c.CourseID = sec.CourseID;
GO

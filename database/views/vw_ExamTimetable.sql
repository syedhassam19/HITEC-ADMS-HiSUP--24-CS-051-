CREATE OR ALTER VIEW vw_ExamTimetable
AS
SELECT ex.ExamID, c.CourseCode, c.CourseTitle, ex.ExamDate, ex.ExamType, ex.RoomNumber
FROM ExamSchedule ex
JOIN Sections sec ON sec.SectionID = ex.SectionID
JOIN Courses c ON c.CourseID = sec.CourseID;
GO

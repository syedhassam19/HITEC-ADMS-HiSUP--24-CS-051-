CREATE OR ALTER VIEW vw_AttendanceShortfall
AS
SELECT a.StudentID, a.SectionID,
       CAST(SUM(CASE WHEN a.Status='Present' THEN 1 ELSE 0 END) AS DECIMAL(5,2)) * 100 / COUNT(*) AS AttendancePct
FROM AttendanceRecords a
GROUP BY a.StudentID, a.SectionID
HAVING CAST(SUM(CASE WHEN a.Status='Present' THEN 1 ELSE 0 END) AS DECIMAL(5,2)) * 100 / COUNT(*) < 75;
GO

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

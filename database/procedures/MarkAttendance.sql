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

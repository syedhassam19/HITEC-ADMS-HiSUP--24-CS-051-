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

/* MERGE: bulk grade import. Update existing grades, insert new ones, delete grades
   that were removed from the import set — all three actions in a single statement. */
CREATE OR ALTER PROCEDURE BulkGradeImportMerge
    @ImportJson NVARCHAR(MAX)   -- [{"EnrollmentID":1,"Marks":88}, ...]
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @Import TABLE (EnrollmentID INT, Marks DECIMAL(5,2));
        INSERT INTO @Import
        SELECT EnrollmentID, Marks FROM OPENJSON(@ImportJson)
        WITH (EnrollmentID INT '$.EnrollmentID', Marks DECIMAL(5,2) '$.Marks');

        MERGE Grades AS tgt
        USING @Import AS src
        ON tgt.EnrollmentID = src.EnrollmentID
        WHEN MATCHED THEN
            UPDATE SET Marks = src.Marks,
                       LetterGrade = dbo.fn_GetLetterGrade(src.Marks),
                       UpdatedAt = SYSDATETIME()
        WHEN NOT MATCHED BY TARGET THEN
            INSERT (EnrollmentID, Marks, LetterGrade)
            VALUES (src.EnrollmentID, src.Marks, dbo.fn_GetLetterGrade(src.Marks))
        WHEN NOT MATCHED BY SOURCE
             AND tgt.EnrollmentID IN (SELECT EnrollmentID FROM Enrollments) THEN
            DELETE;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

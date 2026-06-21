/* Inserts/updates a grade for a student's enrollment; trg_AfterGradeInsert recalculates GPA. */
CREATE OR ALTER PROCEDURE AddExamResult
    @EnrollmentID INT, @Marks DECIMAL(5,2)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Letter NVARCHAR(2) = dbo.fn_GetLetterGrade(@Marks);
    DECLARE @Points DECIMAL(3,2) = CASE @Letter
        WHEN 'A' THEN 4.00 WHEN 'B' THEN 3.00 WHEN 'C' THEN 2.00 WHEN 'D' THEN 1.00 ELSE 0.00 END;

    BEGIN TRY
        BEGIN TRANSACTION;
        MERGE Grades AS tgt
        USING (SELECT @EnrollmentID AS EnrollmentID) AS src
        ON tgt.EnrollmentID = src.EnrollmentID
        WHEN MATCHED THEN UPDATE SET Marks=@Marks, LetterGrade=@Letter, GradePoints=@Points, UpdatedAt=SYSDATETIME()
        WHEN NOT MATCHED THEN INSERT (EnrollmentID, Marks, LetterGrade, GradePoints) VALUES (@EnrollmentID, @Marks, @Letter, @Points);
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

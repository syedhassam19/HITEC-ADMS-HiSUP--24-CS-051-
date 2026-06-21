/* Calculates and stores SGPA/CGPA for a student/semester into Results. */
CREATE OR ALTER PROCEDURE CalculateSemesterGPA
    @StudentID INT, @Semester NVARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @SGPA DECIMAL(3,2), @CGPA DECIMAL(3,2);

        SELECT @SGPA = SUM(c.CreditHours * g.GradePoints) / NULLIF(SUM(c.CreditHours),0)
        FROM Enrollments e
        JOIN Sections s ON e.SectionID = s.SectionID
        JOIN Courses c ON s.CourseID = c.CourseID
        JOIN Grades g ON g.EnrollmentID = e.EnrollmentID
        WHERE e.StudentID = @StudentID AND s.Semester = @Semester;

        SELECT @CGPA = dbo.fn_CalculateCGPA(@StudentID);

        MERGE Results AS tgt
        USING (SELECT @StudentID AS StudentID, @Semester AS Semester) AS src
        ON tgt.StudentID = src.StudentID AND tgt.Semester = src.Semester
        WHEN MATCHED THEN UPDATE SET SGPA = ISNULL(@SGPA,0), CGPA = ISNULL(@CGPA,0), GeneratedDate = SYSDATETIME()
        WHEN NOT MATCHED THEN INSERT (StudentID, Semester, SGPA, CGPA) VALUES (@StudentID, @Semester, ISNULL(@SGPA,0), ISNULL(@CGPA,0));

        UPDATE Students SET CGPA = ISNULL(@CGPA,0) WHERE StudentID = @StudentID;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

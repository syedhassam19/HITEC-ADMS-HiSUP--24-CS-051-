/* Enrolls a student into a section. Checks seats, prerequisites, duplicates.
   Wrapped in an explicit transaction; trigger trg_AfterEnrollment updates SeatsTaken. */
CREATE OR ALTER PROCEDURE EnrollInCourse
    @StudentID INT, @SectionID INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;

        IF EXISTS (SELECT 1 FROM Enrollments WHERE StudentID=@StudentID AND SectionID=@SectionID)
            THROW 51010, 'Student already enrolled in this section.', 1;

        DECLARE @Seats INT, @Limit INT, @CourseID INT;
        SELECT @Seats = SeatsTaken, @Limit = SeatLimit, @CourseID = CourseID
        FROM Sections WITH (UPDLOCK, HOLDLOCK) WHERE SectionID = @SectionID;

        IF @Seats IS NULL
            THROW 51011, 'Section does not exist.', 1;
        IF @Seats >= @Limit
            THROW 51012, 'Section is full.', 1;

        DECLARE @PrereqID INT;
        SELECT @PrereqID = PrerequisiteCourseID FROM Courses WHERE CourseID = @CourseID;
        IF @PrereqID IS NOT NULL AND NOT EXISTS (
            SELECT 1 FROM Enrollments e JOIN Sections s ON e.SectionID = s.SectionID
            JOIN Grades g ON g.EnrollmentID = e.EnrollmentID
            WHERE e.StudentID = @StudentID AND s.CourseID = @PrereqID AND g.LetterGrade NOT IN ('F')
        )
            THROW 51013, 'Prerequisite not satisfied.', 1;

        INSERT INTO Enrollments (StudentID, SectionID) VALUES (@StudentID, @SectionID);

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

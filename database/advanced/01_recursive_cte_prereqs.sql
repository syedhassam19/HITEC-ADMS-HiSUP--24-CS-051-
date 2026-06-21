/* Recursive CTE: full prerequisite chain for any course (handles multi-level chains). */
CREATE OR ALTER PROCEDURE GetCoursePrerequisiteChain
    @CourseID INT
AS
BEGIN
    SET NOCOUNT ON;
    ;WITH PrereqChain AS (
        SELECT CourseID, CourseCode, CourseTitle, PrerequisiteCourseID, 0 AS Depth
        FROM Courses WHERE CourseID = @CourseID
        UNION ALL
        SELECT c.CourseID, c.CourseCode, c.CourseTitle, c.PrerequisiteCourseID, pc.Depth + 1
        FROM Courses c
        JOIN PrereqChain pc ON c.CourseID = pc.PrerequisiteCourseID
    )
    SELECT * FROM PrereqChain ORDER BY Depth;
END;
GO

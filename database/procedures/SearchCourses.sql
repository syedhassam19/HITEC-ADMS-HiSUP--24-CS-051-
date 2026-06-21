/* Injection-safe dynamic search across Courses using sp_executesql. */
CREATE OR ALTER PROCEDURE SearchCourses
    @Keyword NVARCHAR(100) = NULL, @DepartmentID INT = NULL, @MinCredits TINYINT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @sql NVARCHAR(MAX) = N'SELECT CourseID, CourseCode, CourseTitle, CreditHours, DepartmentID FROM Courses WHERE 1=1';
    DECLARE @params NVARCHAR(MAX) = N'@Keyword NVARCHAR(100), @DepartmentID INT, @MinCredits TINYINT';

    IF @Keyword IS NOT NULL
        SET @sql += N' AND (CourseTitle LIKE ''%'' + @Keyword + ''%'' OR CourseCode LIKE ''%'' + @Keyword + ''%'')';
    IF @DepartmentID IS NOT NULL
        SET @sql += N' AND DepartmentID = @DepartmentID';
    IF @MinCredits IS NOT NULL
        SET @sql += N' AND CreditHours >= @MinCredits';

    EXEC sp_executesql @sql, @params, @Keyword=@Keyword, @DepartmentID=@DepartmentID, @MinCredits=@MinCredits;
END;
GO

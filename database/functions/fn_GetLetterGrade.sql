CREATE OR ALTER FUNCTION fn_GetLetterGrade (@Marks DECIMAL(5,2))
RETURNS NVARCHAR(2)
AS
BEGIN
    RETURN CASE
        WHEN @Marks >= 85 THEN 'A'
        WHEN @Marks >= 70 THEN 'B'
        WHEN @Marks >= 60 THEN 'C'
        WHEN @Marks >= 50 THEN 'D'
        ELSE 'F'
    END;
END;
GO

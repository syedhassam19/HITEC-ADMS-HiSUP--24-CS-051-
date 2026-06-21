/* Result report + fee analytics: demonstrates RANK, DENSE_RANK, ROW_NUMBER, NTILE, LAG, LEAD,
   and a running total with SUM() OVER a partition — all required window function types. */
CREATE OR ALTER PROCEDURE GetResultAnalyticsReport
    @Semester NVARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        s.StudentID, s.FirstName, s.LastName, r.SGPA,
        RANK()       OVER (ORDER BY r.SGPA DESC)                  AS RankBySGPA,
        DENSE_RANK() OVER (ORDER BY r.SGPA DESC)                  AS DenseRankBySGPA,
        ROW_NUMBER() OVER (ORDER BY r.SGPA DESC)                  AS RowNum,
        NTILE(4)     OVER (ORDER BY r.SGPA DESC)                  AS QuartileBucket,
        LAG(r.SGPA)  OVER (ORDER BY r.SGPA DESC)                  AS PrevStudentSGPA,
        LEAD(r.SGPA) OVER (ORDER BY r.SGPA DESC)                  AS NextStudentSGPA
    FROM Results r
    JOIN Students s ON s.StudentID = r.StudentID
    WHERE r.Semester = @Semester;
END;
GO

/* Fee analytics: running total of fee collection over time using SUM() OVER. */
CREATE OR ALTER PROCEDURE GetFeeCollectionRunningTotal
AS
BEGIN
    SET NOCOUNT ON;
    SELECT PaymentID, StudentID, AmountPaid, PaymentDate,
           SUM(AmountPaid) OVER (ORDER BY PaymentDate ROWS UNBOUNDED PRECEDING) AS RunningTotal
    FROM FeePayments
    ORDER BY PaymentDate;
END;
GO

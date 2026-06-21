/* Generates a fee slip showing due/paid/balance using fn_GetOutstandingFee. */
CREATE OR ALTER PROCEDURE GenerateFeeSlip
    @StudentID INT, @Semester NVARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT s.RegistrationNo, s.FirstName, s.LastName, fs.Semester, fs.Amount AS DueAmount,
           ISNULL(SUM(fp.AmountPaid),0) AS PaidAmount,
           dbo.fn_GetOutstandingFee(@StudentID, fs.FeeStructureID) AS Outstanding
    FROM Students s
    JOIN Programs p ON p.ProgramID = s.ProgramID
    JOIN FeeStructure fs ON fs.ProgramID = p.ProgramID AND fs.Semester = @Semester
    LEFT JOIN FeePayments fp ON fp.StudentID = s.StudentID AND fp.FeeStructureID = fs.FeeStructureID
    WHERE s.StudentID = @StudentID
    GROUP BY s.RegistrationNo, s.FirstName, s.LastName, fs.Semester, fs.Amount, fs.FeeStructureID;
END;
GO

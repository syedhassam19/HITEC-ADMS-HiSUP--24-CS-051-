/* AFTER INSERT: keeps the running balance consistent (defensive recompute). */
CREATE OR ALTER TRIGGER trg_AfterFeePayment
ON FeePayments
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE fp SET Balance = fs.Amount - (
        SELECT SUM(AmountPaid) FROM FeePayments fp2
        WHERE fp2.StudentID = fp.StudentID AND fp2.FeeStructureID = fp.FeeStructureID
    )
    FROM FeePayments fp
    JOIN inserted i ON fp.PaymentID = i.PaymentID
    JOIN FeeStructure fs ON fs.FeeStructureID = fp.FeeStructureID;
END;
GO

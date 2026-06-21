CREATE OR ALTER FUNCTION fn_GetOutstandingFee (@StudentID INT, @FeeStructureID INT)
RETURNS DECIMAL(10,2)
AS
BEGIN
    DECLARE @Due DECIMAL(10,2), @Paid DECIMAL(10,2);
    SELECT @Due = Amount FROM FeeStructure WHERE FeeStructureID = @FeeStructureID;
    SELECT @Paid = ISNULL(SUM(AmountPaid),0) FROM FeePayments
        WHERE StudentID = @StudentID AND FeeStructureID = @FeeStructureID;
    RETURN ISNULL(@Due,0) - ISNULL(@Paid,0);
END;
GO

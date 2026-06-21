/* Processes a fee payment under READ COMMITTED, demonstrates ACID + deadlock-safe retry pattern. */
CREATE OR ALTER PROCEDURE ProcessFeePayment
    @StudentID INT, @FeeStructureID INT, @AmountPaid DECIMAL(10,2)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

    IF @AmountPaid <= 0
        THROW 51020, 'Payment amount must be positive.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @Due DECIMAL(10,2), @AlreadyPaid DECIMAL(10,2);
        SELECT @Due = Amount FROM FeeStructure WITH (UPDLOCK) WHERE FeeStructureID = @FeeStructureID;
        SELECT @AlreadyPaid = ISNULL(SUM(AmountPaid),0) FROM FeePayments
            WHERE StudentID = @StudentID AND FeeStructureID = @FeeStructureID;

        DECLARE @NewBalance DECIMAL(10,2) = @Due - (@AlreadyPaid + @AmountPaid);

        INSERT INTO FeePayments (StudentID, FeeStructureID, AmountPaid, Balance)
        VALUES (@StudentID, @FeeStructureID, @AmountPaid, @NewBalance);

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        IF ERROR_NUMBER() = 1205
            THROW 51021, 'Deadlock detected — caller should retry.', 1;
        THROW;
    END CATCH
END;
GO

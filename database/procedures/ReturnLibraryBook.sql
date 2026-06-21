/* Marks a library issue as returned. Fine calculated via trigger trg_AfterLibraryReturn. */
CREATE OR ALTER PROCEDURE ReturnLibraryBook
    @IssueID INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        IF NOT EXISTS (SELECT 1 FROM LibraryIssues WHERE IssueID = @IssueID AND ReturnDate IS NULL)
            THROW 51060, 'Issue record not found or already returned.', 1;

        UPDATE LibraryIssues SET ReturnDate = CAST(GETDATE() AS DATE) WHERE IssueID = @IssueID;
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

/* Issues a library item to a student, decrements CopiesAvailable via trigger. */
CREATE OR ALTER PROCEDURE IssueLibraryBook
    @ItemID INT, @StudentID INT, @DueDate DATE
AS
BEGIN
    SET NOCOUNT ON;
    IF dbo.fn_IsLibraryItemAvailable(@ItemID) = 0
        THROW 51050, 'No copies available for this item.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;
        INSERT INTO LibraryIssues (ItemID, StudentID, DueDate)
        VALUES (@ItemID, @StudentID, @DueDate);

        UPDATE LibraryItems SET CopiesAvailable = CopiesAvailable - 1 WHERE ItemID = @ItemID;
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

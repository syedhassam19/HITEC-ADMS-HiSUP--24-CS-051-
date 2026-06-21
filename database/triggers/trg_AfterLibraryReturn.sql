/* AFTER UPDATE: when ReturnDate is set, restore CopiesAvailable and compute a late fine. */
CREATE OR ALTER TRIGGER trg_AfterLibraryReturn
ON LibraryIssues
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT UPDATE(ReturnDate) RETURN;

    UPDATE li SET CopiesAvailable = CopiesAvailable + 1
    FROM LibraryItems li
    JOIN inserted i ON li.ItemID = i.ItemID
    JOIN deleted d ON i.IssueID = d.IssueID
    WHERE d.ReturnDate IS NULL AND i.ReturnDate IS NOT NULL;

    UPDATE iss SET FineAmount = CASE WHEN DATEDIFF(DAY, iss.DueDate, iss.ReturnDate) > 0
                                      THEN DATEDIFF(DAY, iss.DueDate, iss.ReturnDate) * 10.0 ELSE 0 END
    FROM LibraryIssues iss
    JOIN inserted i ON iss.IssueID = i.IssueID
    WHERE i.ReturnDate IS NOT NULL;
END;
GO

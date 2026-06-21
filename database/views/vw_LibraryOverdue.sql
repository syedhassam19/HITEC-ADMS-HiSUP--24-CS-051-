CREATE OR ALTER VIEW vw_LibraryOverdue
AS
SELECT li.IssueID, li.StudentID, li.ItemID, li.DueDate,
       DATEDIFF(DAY, li.DueDate, GETDATE()) AS DaysOverdue
FROM LibraryIssues li
WHERE li.ReturnDate IS NULL AND li.DueDate < CAST(GETDATE() AS DATE);
GO

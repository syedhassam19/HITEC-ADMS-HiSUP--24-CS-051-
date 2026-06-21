/* Filtered index: only indexes currently-unreturned library issues — much smaller & faster
   than indexing the whole table, since most rows have ReturnDate populated. */
CREATE NONCLUSTERED INDEX IX_LibraryIssues_Outstanding
ON LibraryIssues(DueDate)
WHERE ReturnDate IS NULL;
GO

/* Updatable, schema-bound view over LibraryItems for the library admin page. */
CREATE OR ALTER VIEW vw_LibraryCatalog
WITH SCHEMABINDING
AS
SELECT ItemID, Title, Author, ISBN, Category, CopiesTotal, CopiesAvailable
FROM dbo.LibraryItems;
GO

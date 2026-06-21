/* Full-text index on LibraryItems(Title, Author) for the library search page.
   Requires a unique single-column index first (full-text key). */
CREATE UNIQUE INDEX UX_LibraryItems_ItemID ON LibraryItems(ItemID);
GO
CREATE FULLTEXT CATALOG HiSUP_FTCatalog AS DEFAULT;
GO
CREATE FULLTEXT INDEX ON LibraryItems(Title, Author)
KEY INDEX UX_LibraryItems_ItemID
WITH STOPLIST = SYSTEM;
GO

-- Example usage in the library search page (replace LIKE '%x%' patterns):
-- SELECT * FROM LibraryItems WHERE CONTAINS((Title, Author), @SearchTerm);
-- SELECT * FROM LibraryItems WHERE FREETEXT((Title, Author), @SearchTerm);

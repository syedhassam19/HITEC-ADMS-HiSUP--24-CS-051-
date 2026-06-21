# Execution Plan Evidence (fill in with real screenshots before submission)

For the project report, capture before/after execution plans for these 3 queries:

1. **Enrollment lookup by section**
   `SELECT * FROM Enrollments WHERE SectionID = 12;`
   - Before `IX_Enrollments_SectionID`: Clustered Index Scan (full table scan equivalent)
   - After: Index Seek on IX_Enrollments_SectionID — drastically fewer logical reads

2. **Overdue library books**
   `SELECT * FROM LibraryIssues WHERE ReturnDate IS NULL AND DueDate < GETDATE();`
   - Before filtered index: Table Scan
   - After `IX_LibraryIssues_Outstanding`: Index Seek (filtered index is tiny — only unreturned rows)

3. **Fee payments by date range**
   `SELECT * FROM FeePayments WHERE PaymentDate BETWEEN '2025-01-01' AND '2025-06-01';`
   - Before `IX_FeePayments_PaymentDate`: Clustered Index Scan
   - After: Index Seek + Key Lookup (or covering, if you extend with INCLUDE)

How to capture: In SSMS, click "Include Actual Execution Plan" (Ctrl+M) before running each
query. Run once before creating the index, screenshot the plan, then run the CREATE INDEX
script, re-run the query, and screenshot again. Paste both side by side in project_report.pdf.

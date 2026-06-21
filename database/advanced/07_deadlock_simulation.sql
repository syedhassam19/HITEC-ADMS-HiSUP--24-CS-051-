/* Deadlock simulation — run Session A and Session B at the same time in two SSMS windows.
   SQL Server will pick one as the "deadlock victim" and kill it with error 1205. */

-- Session A:
BEGIN TRANSACTION;
UPDATE Students SET CGPA = CGPA WHERE StudentID = 1;
WAITFOR DELAY '00:00:05';
UPDATE FeePayments SET Balance = Balance WHERE PaymentID = 1;
COMMIT TRANSACTION;

-- Session B (run within the 5-second window):
BEGIN TRANSACTION;
UPDATE FeePayments SET Balance = Balance WHERE PaymentID = 1;
WAITFOR DELAY '00:00:05';
UPDATE Students SET CGPA = CGPA WHERE StudentID = 1;
COMMIT TRANSACTION;

-- One session will fail with: "Transaction (Process ID xx) was deadlocked ... error 1205".
-- Log it:
INSERT INTO AuditLog (TableName, Operation, RecordID, NewValue, ChangedBy)
VALUES ('Students/FeePayments', 'UPDATE', 'deadlock-test',
        'Deadlock reproduced — error 1205, one session chosen as victim', SUSER_SNAME());

/* C# retry pattern (see src/HiSUP/Services/DbRetryHelper.cs):
   catch SqlException where Number == 1205, retry up to 3 times with a short backoff
   before surfacing the error to the user. */

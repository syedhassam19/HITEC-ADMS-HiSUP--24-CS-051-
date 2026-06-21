/* Documented isolation-level test — run Session A and Session B side by side in SSMS
   (two query windows) to demonstrate the difference. Paste both outputs into the report. */

-- ===== TEST 1: READ COMMITTED (default) — allows non-repeatable reads =====
-- Session A:
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
BEGIN TRANSACTION;
SELECT Balance FROM FeePayments WHERE PaymentID = 1;  -- first read
-- (pause here, switch to Session B)
-- Session B (run while Session A is paused):
--   UPDATE FeePayments SET Balance = Balance - 100 WHERE PaymentID = 1; -- and COMMIT
-- Session A (resume):
SELECT Balance FROM FeePayments WHERE PaymentID = 1;  -- second read shows the NEW value
COMMIT TRANSACTION;
-- Result: the two reads in Session A return DIFFERENT values — a non-repeatable read,
-- which READ COMMITTED permits.

-- ===== TEST 2: SERIALIZABLE — prevents non-repeatable reads and phantom rows =====
-- Session A:
SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;
BEGIN TRANSACTION;
SELECT Balance FROM FeePayments WHERE PaymentID = 1;  -- first read, takes a range lock
-- Session B now BLOCKS on its UPDATE until Session A commits or rolls back.
SELECT Balance FROM FeePayments WHERE PaymentID = 1;  -- second read returns the SAME value
COMMIT TRANSACTION;
-- Result: SERIALIZABLE blocks Session B until Session A finishes, guaranteeing repeatable reads
-- at the cost of reduced concurrency — this is why ProcessFeePayment intentionally uses
-- READ COMMITTED + row locking (UPDLOCK) instead of full SERIALIZABLE.

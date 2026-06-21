/* Column-level encryption for CNIC and BankAccount using ENCRYPTBYPASSPHRASE.
   The passphrase must come from an environment variable / secret manager in production —
   never hard-coded in committed SQL. Placeholder shown here for local dev only. */

-- Storing an encrypted value:
-- UPDATE Students
-- SET CNIC_Enc = ENCRYPTBYPASSPHRASE('REPLACE_WITH_SECRET', '3520112345671'),
--     BankAccount_Enc = ENCRYPTBYPASSPHRASE('REPLACE_WITH_SECRET', 'PK36HABB0000001234567890')
-- WHERE StudentID = 1;

-- Reading it back (decryption), only callable by roles permitted to know the secret:
CREATE OR ALTER FUNCTION dbo.fn_DecryptCNIC(@CNIC_Enc VARBINARY(256), @Passphrase NVARCHAR(100))
RETURNS NVARCHAR(20)
AS
BEGIN
    RETURN CONVERT(NVARCHAR(20), DECRYPTBYPASSPHRASE(@Passphrase, @CNIC_Enc));
END;
GO

-- Application-side: the passphrase is read from an environment variable
-- (e.g. builder.Configuration["Encryption:Passphrase"] sourced from a platform secret),
-- never embedded in source control.

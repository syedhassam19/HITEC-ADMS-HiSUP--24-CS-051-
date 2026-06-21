/* Registers a new student + linked user account, inside a transaction. */
CREATE OR ALTER PROCEDURE RegisterStudent
    @FirstName NVARCHAR(50), @LastName NVARCHAR(50), @Email NVARCHAR(100),
    @DepartmentID INT, @ProgramID INT, @EnrollmentYear INT,
    @Username NVARCHAR(50), @PasswordHash NVARCHAR(256),
    @NewStudentID INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    IF @Email NOT LIKE '%_@__%.__%'
        THROW 51000, 'Invalid email format.', 1;
    IF NOT EXISTS (SELECT 1 FROM Departments WHERE DepartmentID = @DepartmentID)
        THROW 51001, 'Department does not exist.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;
            DECLARE @UserID INT;
            INSERT INTO UserAccounts (Username, PasswordHash, Role)
            VALUES (@Username, @PasswordHash, 'Student');
            SET @UserID = SCOPE_IDENTITY();

            INSERT INTO Students (UserID, RegistrationNo, FirstName, LastName, Email,
                                   DepartmentID, ProgramID, EnrollmentYear)
            VALUES (@UserID, CONCAT('HU-', @EnrollmentYear, '-', RIGHT('0000' + CAST(NEXT VALUE FOR seq_reg AS VARCHAR(4)),4)),
                    @FirstName, @LastName, @Email, @DepartmentID, @ProgramID, @EnrollmentYear);
            SET @NewStudentID = SCOPE_IDENTITY();
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

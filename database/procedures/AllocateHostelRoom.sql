/* Allocates a hostel room to a student inside a transaction with room-availability check. */
CREATE OR ALTER PROCEDURE AllocateHostelRoom
    @StudentID INT, @HostelID INT, @RoomNumber NVARCHAR(10)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;

        IF EXISTS (SELECT 1 FROM HostelAllotments WHERE StudentID = @StudentID)
            THROW 51040, 'Student already has a hostel room allotted.', 1;

        IF EXISTS (SELECT 1 FROM HostelAllotments WHERE HostelID = @HostelID AND RoomNumber = @RoomNumber)
            THROW 51041, 'Room already occupied.', 1;

        INSERT INTO HostelAllotments (HostelID, StudentID, RoomNumber)
        VALUES (@HostelID, @StudentID, @RoomNumber);

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

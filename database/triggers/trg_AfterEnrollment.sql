/* AFTER INSERT: bump SeatsTaken on the section when a student enrolls. */
CREATE OR ALTER TRIGGER trg_AfterEnrollment
ON Enrollments
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE s SET SeatsTaken = SeatsTaken + 1
    FROM Sections s JOIN inserted i ON s.SectionID = i.SectionID;
END;
GO

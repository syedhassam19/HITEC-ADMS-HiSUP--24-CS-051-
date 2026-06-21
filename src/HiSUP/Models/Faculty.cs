namespace HiSUP.Models;

public class Faculty
{
    public int FacultyID { get; set; }
    public int? UserID { get; set; }
    public string FirstName { get; set; } = string.Empty;
    public string LastName { get; set; } = string.Empty;
    public string Email { get; set; } = string.Empty;
    public int DepartmentID { get; set; }
    public string Designation { get; set; } = "Lecturer";
}

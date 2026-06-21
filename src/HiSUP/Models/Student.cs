namespace HiSUP.Models;

public class Student
{
    public int StudentID { get; set; }
    public int? UserID { get; set; }
    public string RegistrationNo { get; set; } = string.Empty;
    public string FirstName { get; set; } = string.Empty;
    public string LastName { get; set; } = string.Empty;
    public string Email { get; set; } = string.Empty;
    public string? Phone { get; set; }
    public int DepartmentID { get; set; }
    public int ProgramID { get; set; }
    public int EnrollmentYear { get; set; }
    public decimal CGPA { get; set; }
    public string Status { get; set; } = "Active";
    public DateTime CreatedAt { get; set; }
}

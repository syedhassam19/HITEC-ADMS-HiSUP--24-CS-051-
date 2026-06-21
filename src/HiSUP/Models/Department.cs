using System.ComponentModel.DataAnnotations;

namespace HiSUP.Models;

public class Department
{
    public int DepartmentID { get; set; }
    public string DeptName { get; set; } = string.Empty;
    public string DeptCode { get; set; } = string.Empty;
    public int? EstablishedYear { get; set; }
}

public class Program_
{
    [Key]
    public int ProgramID { get; set; }
    public string ProgramName { get; set; } = string.Empty;
    public int DepartmentID { get; set; }
    public byte DurationYears { get; set; }
}

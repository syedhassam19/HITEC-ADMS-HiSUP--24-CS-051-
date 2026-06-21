namespace HiSUP.Models;

public class Course
{
    public int CourseID { get; set; }
    public string CourseCode { get; set; } = string.Empty;
    public string CourseTitle { get; set; } = string.Empty;
    public byte CreditHours { get; set; }
    public int DepartmentID { get; set; }
    public int? PrerequisiteCourseID { get; set; }
}

public class Section
{
    public int SectionID { get; set; }
    public int CourseID { get; set; }
    public int FacultyID { get; set; }
    public string Semester { get; set; } = string.Empty;
    public int SeatLimit { get; set; }
    public int SeatsTaken { get; set; }
    public string? RoomNumber { get; set; }
}

public class Enrollment
{
    public int EnrollmentID { get; set; }
    public int StudentID { get; set; }
    public int SectionID { get; set; }
    public DateTime EnrollDate { get; set; }
    public string Status { get; set; } = "Active";
}

public class Grade
{
    public int GradeID { get; set; }
    public int EnrollmentID { get; set; }
    public decimal? Marks { get; set; }
    public string? LetterGrade { get; set; }
    public decimal? GradePoints { get; set; }
}

using System.ComponentModel.DataAnnotations;

namespace HiSUP.Models;

public class LibraryItem
{
    [Key]
    public int ItemID { get; set; }
    public string Title { get; set; } = string.Empty;
    public string Author { get; set; } = string.Empty;
    public string? ISBN { get; set; }
    public string? Category { get; set; }
    public int CopiesTotal { get; set; }
    public int CopiesAvailable { get; set; }
}

public class LibraryIssue
{
    [Key]
    public int IssueID { get; set; }
    public int ItemID { get; set; }
    public int StudentID { get; set; }
    public DateTime IssueDate { get; set; }
    public DateTime DueDate { get; set; }
    public DateTime? ReturnDate { get; set; }
    public decimal FineAmount { get; set; }
}

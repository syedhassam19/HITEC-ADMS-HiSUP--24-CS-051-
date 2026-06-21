using System.ComponentModel.DataAnnotations;

namespace HiSUP.Models;

public class FeeStructure
{
    public int FeeStructureID { get; set; }
    public int ProgramID { get; set; }
    public string Semester { get; set; } = string.Empty;
    public decimal Amount { get; set; }
}

public class FeePayment
{
    [Key]
    public int PaymentID { get; set; }
    public int StudentID { get; set; }
    public int FeeStructureID { get; set; }
    public decimal AmountPaid { get; set; }
    public DateTime PaymentDate { get; set; }
    public decimal Balance { get; set; }
}

public class AuditLog
{
    [Key]
    public long AuditID { get; set; }
    public string TableName { get; set; } = string.Empty;
    public string Operation { get; set; } = string.Empty;
    public string? RecordID { get; set; }
    public string? OldValue { get; set; }
    public string? NewValue { get; set; }
    public string ChangedBy { get; set; } = string.Empty;
    public DateTime ChangedAt { get; set; }
}

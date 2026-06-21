using Microsoft.EntityFrameworkCore;
using HiSUP.Models;

namespace HiSUP.Data;

public class HiSUPContext : DbContext
{
    public HiSUPContext(DbContextOptions<HiSUPContext> options) : base(options) { }

    public DbSet<Student> Students => Set<Student>();
    public DbSet<Faculty> Faculty => Set<Faculty>();
    public DbSet<Department> Departments => Set<Department>();
    public DbSet<Program_> Programs => Set<Program_>();
    public DbSet<Course> Courses => Set<Course>();
    public DbSet<Section> Sections => Set<Section>();
    public DbSet<Enrollment> Enrollments => Set<Enrollment>();
    public DbSet<Grade> Grades => Set<Grade>();
    public DbSet<LibraryItem> LibraryItems => Set<LibraryItem>();
    public DbSet<LibraryIssue> LibraryIssues => Set<LibraryIssue>();
    public DbSet<FeeStructure> FeeStructures => Set<FeeStructure>();
    public DbSet<FeePayment> FeePayments => Set<FeePayment>();
    public DbSet<AuditLog> AuditLogs => Set<AuditLog>();

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        // Table names match the SQL schema exactly (PascalCase, singular per the .sql script).
        modelBuilder.Entity<Student>().ToTable("Students");
        modelBuilder.Entity<Faculty>().ToTable("Faculty");
        modelBuilder.Entity<Department>().ToTable("Departments");
        modelBuilder.Entity<Program_>().ToTable("Programs");
        modelBuilder.Entity<Course>().ToTable("Courses");
        modelBuilder.Entity<Section>().ToTable("Sections");
        modelBuilder.Entity<Enrollment>().ToTable("Enrollments");
        modelBuilder.Entity<Grade>().ToTable("Grades");
        modelBuilder.Entity<LibraryItem>().ToTable("LibraryItems");
        modelBuilder.Entity<LibraryIssue>().ToTable("LibraryIssues");
        modelBuilder.Entity<FeeStructure>().ToTable("FeeStructure");
        modelBuilder.Entity<FeePayment>().ToTable("FeePayments");
        modelBuilder.Entity<AuditLog>().ToTable("AuditLog");

        base.OnModelCreating(modelBuilder);
    }
}

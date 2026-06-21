using Microsoft.Data.SqlClient;
using Microsoft.Extensions.Configuration;
using System.Data;

namespace HiSUP.Services;

/// <summary>
/// ADO.NET wrapper for calling stored procedures directly — used for everything that carries
/// business logic (enrollment, fee payment, hostel allocation) so the database stays the
/// single source of truth, per the course requirement to use both EF Core and raw ADO.NET.
/// Includes the deadlock-retry pattern required by Module 4 (catches SQL error 1205).
/// </summary>
public class StoredProcedureService
{
    private readonly string _connectionString;

    public StoredProcedureService(IConfiguration config)
    {
        _connectionString = config.GetConnectionString("HiSUP_DB")
            ?? throw new InvalidOperationException("Connection string 'HiSUP_DB' not configured.");
    }

    public async Task<int> EnrollInCourseAsync(int studentId, int sectionId, int maxRetries = 3)
    {
        for (int attempt = 1; attempt <= maxRetries; attempt++)
        {
            try
            {
                using var conn = new SqlConnection(_connectionString);
                using var cmd = new SqlCommand("EnrollInCourse", conn) { CommandType = CommandType.StoredProcedure };
                cmd.Parameters.AddWithValue("@StudentID", studentId);
                cmd.Parameters.AddWithValue("@SectionID", sectionId);
                await conn.OpenAsync();
                await cmd.ExecuteNonQueryAsync();
                return 0; // success
            }
            catch (SqlException ex) when (ex.Number == 1205 && attempt < maxRetries)
            {
                // Deadlock victim — wait briefly with jitter, then retry.
                await Task.Delay(150 * attempt);
            }
        }
        throw new InvalidOperationException("Enrollment failed after retrying a deadlocked transaction.");
    }

    public async Task ProcessFeePaymentAsync(int studentId, int feeStructureId, decimal amount, int maxRetries = 3)
    {
        for (int attempt = 1; attempt <= maxRetries; attempt++)
        {
            try
            {
                using var conn = new SqlConnection(_connectionString);
                using var cmd = new SqlCommand("ProcessFeePayment", conn) { CommandType = CommandType.StoredProcedure };
                cmd.Parameters.AddWithValue("@StudentID", studentId);
                cmd.Parameters.AddWithValue("@FeeStructureID", feeStructureId);
                cmd.Parameters.AddWithValue("@AmountPaid", amount);
                await conn.OpenAsync();
                await cmd.ExecuteNonQueryAsync();
                return;
            }
            catch (SqlException ex) when (ex.Number == 1205 && attempt < maxRetries)
            {
                await Task.Delay(150 * attempt);
            }
        }
        throw new InvalidOperationException("Fee payment failed after retrying a deadlocked transaction.");
    }
}

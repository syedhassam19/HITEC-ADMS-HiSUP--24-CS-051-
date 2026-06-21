# HiSUP: HITEC Smart University Portal

## Live Site
_Add your deployed URL here after completing Phase 5 (e.g. https://hisup-<rollno>.azurewebsites.net)_

## Team
| Name | Roll No | Contribution |
|---|---|---|
| _Your Name_ | _Roll No_ | Full stack |

## Stack
ASP.NET Core 8 · SQL Server 2019+ · Entity Framework Core 8 · ADO.NET · Bootstrap-free custom design system

## Local Setup
1. Run `database/HiSUP_DB_Script.sql` in SSMS to create and seed `HiSUP_DB`.
2. Run the scripts in `database/security/` separately afterward (they need elevated permissions).
3. Set your local connection string in `src/HiSUP/appsettings.Development.json`.
4. From `src/HiSUP/`: `dotnet restore && dotnet ef migrations add InitialCreate && dotnet ef database update && dotnet run`

## ADMS Concepts — Where to Find Each One
| Concept | Location |
|---|---|
| ER Diagram | `docs/erd.png` |
| Normalisation steps | `docs/project_report.pdf` |
| Stored procedures (16) | `database/procedures/` |
| User-defined functions (5) | `database/functions/` |
| Triggers incl. 1 INSTEAD OF | `database/triggers/` |
| Views incl. 2 updatable/schema-bound | `database/views/` |
| Indexes incl. filtered + covering | `database/indexes/` |
| Full-text search | `database/indexes/04_fulltext_search.sql` |
| Transactions + SAVEPOINT | `database/procedures/ProcessFeePayment.sql`, `BulkResultUpload.sql` |
| Isolation level test | `database/advanced/06_isolation_levels_test.sql` |
| Deadlock simulation + retry | `database/advanced/07_deadlock_simulation.sql`, `src/HiSUP/Services/StoredProcedureService.cs` |
| Roles + GRANT/DENY | `database/security/01_roles_and_permissions.sql` |
| Row-Level Security | `database/security/02_row_level_security.sql` |
| Column encryption | `database/security/03_column_encryption.sql` |
| Audit log triggers | `database/triggers/trg_AuditStudentUpdate.sql` |
| Recursive + regular CTE | `database/advanced/01_recursive_cte_prereqs.sql`, `02_cte_top_student_per_department.sql` |
| Window functions | `database/advanced/03_window_functions_report.sql` |
| Dynamic SQL | `database/procedures/SearchCourses.sql` |
| PIVOT / UNPIVOT | `database/advanced/04_pivot_unpivot_attendance.sql` |
| MERGE | `database/advanced/05_merge_bulk_grade_import.sql` |
| Backup / restore | `database/backup/` |
| Cloud migration | this README, once Phase 5 is complete |
| ASP.NET Core + EF Core + ADO.NET | `src/HiSUP/` |
| Live deployment | URL at top of this file |

## ER Diagram
See `docs/erd.png` (draw using the entity list in `docs/erd_notes.md`).

## AI Tools Used
See `docs/ai_usage_log.md`.

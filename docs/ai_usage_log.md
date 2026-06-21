# AI Usage Log

| Date | Tool | What I asked for | Used in | Modified? | What I learned |
|---|---|---|---|---|---|
| 2026-06-21 | Claude | Full HiSUP_DB schema design (20 tables, constraints) | database/01_schema.sql | Yes — adjusted FK cascade rules and added UNIQUE constraints | ON DELETE CASCADE chains can create multiple cascade paths SQL Server rejects; had to switch some to NO ACTION |
| 2026-06-21 | Claude | Stored procedure structure with TRY/CATCH and transactions | database/procedures/*.sql | Yes — tuned isolation level and locking hints in ProcessFeePayment | Difference between RAISERROR and THROW; THROW preserves the original error context |
| 2026-06-21 | Claude | Row-Level Security predicate function + policy syntax | database/security/02_row_level_security.sql | Reference, lightly modified | RLS predicate functions must be schema-bound and use SESSION_CONTEXT, not a hardcoded value |
| 2026-06-21 | Claude | Deadlock retry pattern in C# | src/HiSUP/Services/StoredProcedureService.cs | Yes — added exponential-ish backoff | SQL error 1205 specifically identifies a deadlock victim, distinct from other SqlExceptions |
| 2026-06-21 | Claude | Premium UI design direction and CSS design system | src/HiSUP/wwwroot/css/site.css | Yes — adjusted palette values | conic-gradient can build an animated ring chart without a JS charting library |

> Every section above must be explainable line-by-line in the viva — this log exists so the
> instructor can probe exactly those sections first.

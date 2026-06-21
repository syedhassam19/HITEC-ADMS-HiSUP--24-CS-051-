# Normalisation — Students, Enrollments, FeePayments

## 1. Students

**Unnormalised (UNF)** — a single wide row mixing student, department, and program data:
`Students(StudentID, Name, Email, DeptName, DeptCode, ProgramName, ProgramDuration, CGPA)`

**Functional dependencies observed:**
- `StudentID → Name, Email, DeptName, DeptCode, ProgramName, ProgramDuration, CGPA`
- `DeptCode → DeptName` (transitive — department name depends on department code, not on the student)
- `ProgramName → ProgramDuration` (transitive — program duration depends on the program, not the student)

**1NF**: All attributes are already atomic (no repeating groups), so UNF → 1NF requires no change here.

**2NF**: The table has a single-column primary key (`StudentID`), so there are no partial dependencies on
part of a composite key — 1NF table is automatically in 2NF.

**3NF**: `DeptCode → DeptName` and `ProgramName → ProgramDuration` are **transitive dependencies**
(non-key attributes depending on other non-key attributes, not directly on `StudentID`). Split out:
- `Departments(DepartmentID PK, DeptName, DeptCode)`
- `Programs(ProgramID PK, ProgramName, DurationYears, DepartmentID FK)`
- `Students(StudentID PK, Name, Email, CGPA, DepartmentID FK, ProgramID FK)`

Now every non-key attribute depends on the whole key and nothing but the key. **3NF achieved.**

---

## 2. Enrollments

**Unnormalised** — one row per enrollment repeating course and faculty details:
`Enrollments(StudentID, CourseCode, CourseTitle, CreditHours, FacultyName, Semester, Marks)`

**Functional dependencies:**
- `(StudentID, CourseCode, Semester) → Marks` (the actual enrollment fact)
- `CourseCode → CourseTitle, CreditHours` (transitive — depends only on the course)
- A section's faculty depends on `(CourseCode, Semester)`, not on the student at all

**1NF**: Atomic columns already — satisfied.

**2NF**: The natural key is composite: `(StudentID, CourseCode, Semester)`. `CourseTitle` and
`CreditHours` depend only on `CourseCode` — part of the key, not the whole key. This is a
**partial dependency**, violating 2NF. Split out:
- `Courses(CourseID PK, CourseCode, CourseTitle, CreditHours)`
- `Sections(SectionID PK, CourseID FK, FacultyID FK, Semester)`
- `Enrollments(EnrollmentID PK, StudentID FK, SectionID FK)`

**3NF**: With `Marks`/`LetterGrade` separated into their own `Grades` table (one grade per
enrollment, not duplicated per query), there are no remaining transitive dependencies.
**3NF achieved.**

---

## 3. FeePayments

**Unnormalised:**
`FeePayments(StudentID, StudentName, ProgramName, Semester, FeeAmount, AmountPaid, PaymentDate)`

**Functional dependencies:**
- `(StudentID, Semester) → AmountPaid, PaymentDate` (the actual payment fact)
- `StudentID → StudentName` (transitive)
- `(ProgramName, Semester) → FeeAmount` (transitive — fee schedule depends on program+semester, not the student)

**1NF**: Atomic — satisfied.

**2NF**: Composite key implied is `(StudentID, Semester)`; `StudentName` depends only on
`StudentID` (part of the key) — partial dependency. Split `Students` out (already done above).

**3NF**: `FeeAmount` depends on `(ProgramName, Semester)`, which is a transitive dependency
through the student's program, not a direct fact about the payment. Split out:
- `FeeStructure(FeeStructureID PK, ProgramID FK, Semester, Amount)`
- `FeePayments(PaymentID PK, StudentID FK, FeeStructureID FK, AmountPaid, PaymentDate, Balance)`

Every non-key attribute now depends only on the payment's own key. **3NF achieved.**

(All three tables also satisfy BCNF: every determinant in the resulting schema is a candidate key —
e.g. in `FeeStructure`, `(ProgramID, Semester)` is the only determinant and it's the candidate key.)

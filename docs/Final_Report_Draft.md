# Final Project — Student Performance & Academic Analytics System

**Course:** COMP 036 — R Programming  
**Group:** R Group 1  
**Repository:** [icyclestick/student-performance-analytics](https://github.com/icyclestick/student-performance-analytics)  
**Presentation Video:** [Google Drive — R_FINAL_vids](https://drive.google.com/drive/folders/1S1RsHtzmoH-XhsQXgVZlDNM2xQm-Q4Uy?usp=sharing)

| Member | Role | Git Branch | Assigned File(s) |
| --- | --- | --- | --- |
| Aisaiah Francis G. Alidio | Project Lead, Integration & Git Workflow | `AlidioAisaiah` | `main.R` |
| Ashley Nicole S. Fullero | Developer — Create, Read & Validation | `FulleroAshley` | `crud_create_read.R` |
| Jen Patrick G. Nataba | Developer — Filter, Update & Delete | `NatabaJenPatrick` | `crud_filter_update_delete.R` |
| Jyeshua Rey L. Velasco | Data Analyst, Visualization & Docs Lead | `VelascoJyeshua` | `analytics_viz.R`, Final Report |

---

## 1. Introduction & System Architecture (Aisaiah Francis G. Alidio)

### 1.1 Project Objective

The Student Performance & Academic Analytics System is a menu-driven console application written in R. It manages an in-memory `student_records` data frame with 10 columns, supports full Create, Read, Search/Filter, Update, and Delete (CRUD) operations, persists records to and from a local CSV file, computes descriptive statistics, and exports `ggplot2` visualizations as PNG images.

The application starts with an empty data frame (0 pre-defined records) and builds the working dataset through user input or by loading a CSV file.

### 1.2 System Architecture

| File | Owner | Responsibility |
| --- | --- | --- |
| `main.R` | Alidio | Dependency checks, shared schema, module loading, menu loop, CSV persistence |
| `crud_create_read.R` | Fullero | Input validation, Add Record, View All Records |
| `crud_filter_update_delete.R` | Nataba | Search/Filter, Update Grades, Delete Record |
| `analytics_viz.R` | Velasco | Summary statistics and `ggplot2` visualizations |

`main.R` loads `dplyr` and `ggplot2`, defines the shared 10-column schema, sources the three module files, and runs an interactive `readline()` menu:

1. Add Student Record
2. View All Records
3. Search / Filter Records (Program or Remarks)
4. Update Student Grades
5. Delete Student Record
6. Save Records to CSV
7. Load Records from CSV
8. View Summary Statistics
9. Generate & Save `ggplot2` Visualizations
0. Exit

All module functions are pure with respect to `student_records`: they accept the current `data.frame` as an argument and return the updated `data.frame` without using `<<-`. `main.R` guards each module call with `validate_returned_records()` so an invalid return value cannot corrupt the in-memory dataset.

### 1.3 Data Model (`student_records`)

| # | Column | R Data Type | Rules / Description |
| ---: | --- | --- | --- |
| 1 | `StudentId` | `integer` | Unique, auto-increment starting at `2026001` |
| 2 | `FullName` | `character` | Non-empty string |
| 3 | `Program` | `character` | Degree program (e.g., `BSIT`, `BSCS`, `BSIS`) |
| 4 | `YearLevel` | `integer` | Whole number from `1` to `4` |
| 5 | `MidtermGrade` | `numeric` | `0.00` to `100.00` |
| 6 | `FinalExamGrade` | `numeric` | `0.00` to `100.00` |
| 7 | `AttendanceRate` | `numeric` | `0.0` to `100.0` |
| 8 | `FinalAverage` | `numeric` | `(MidtermGrade * 0.40) + (FinalExamGrade * 0.60)` |
| 9 | `Remarks` | `character` | `"Passed"` if `FinalAverage >= 75.00`, else `"Failed"` |
| 10 | `DateRecorded` | `Date` | `Sys.Date()` at encoding time |

### 1.4 CSV Persistence

`save_records_csv()` validates the 10-column schema, formats `DateRecorded` as `YYYY-MM-DD`, and writes the table with `write.csv(..., row.names = FALSE)`. `load_records_csv()` reads every column as character first, validates required columns, checks for duplicate `StudentId` values, and strictly parses `integer`, `numeric`, `character`, and `Date` fields so the original column types are restored after reload.

> **Screenshot placeholder:** `main.R` source code and RStudio console output showing CSV Save/Load with the exported CSV contents.

---

## 2. Create, Read & Validation (Ashley Nicole S. Fullero)

`crud_create_read.R` implements the Create and Read side of the system:

- **Reusable validators** reject blank names/programs, non-whole or out-of-range year levels, non-finite values, and grades/attendance outside `0`–`100`. Typing `cancel` at any prompt aborts the operation without changing existing records.
- **Add Record** auto-generates the next `StudentId` (`2026001` for an empty table, otherwise `max(StudentId) + 1`), computes the weighted `FinalAverage`, sets `Remarks` using the 75.00 passing threshold, and records `Sys.Date()`.
- **View All Records** handles the empty-table case gracefully and prints a formatted display copy without mutating the stored column types.

> **Screenshot placeholders:** `crud_create_read.R` source code; console output showing the empty-table view, invalid input rejection, record creation, and the full record table.

---

## 3. Search/Filter, Update & Delete (Jen Patrick G. Nataba)

`crud_filter_update_delete.R` implements the remaining CRUD operations:

- **Search/Filter** uses `dplyr::filter` to retrieve records by `Program` or by `Remarks`, with friendly messages when no records match.
- **Update Grades** locates a record by `StudentId`, validates the new grades, and automatically recalculates `FinalAverage` and `Remarks`.
- **Delete Record** removes a record by `StudentId` after a confirmation prompt and reports missing IDs cleanly.
- **Merge-conflict exercise:** Jen Patrick and Aisaiah intentionally edited the same menu title/option-label section in `main.R` on their branches; the conflict was resolved while preserving both intended updates.

> **Screenshot placeholders:** `crud_filter_update_delete.R` source code; console output for filtering by `Program` and `Remarks`, grade update showing a Failed-to-Passed status change, delete confirmation, and invalid-ID handling.

---

## 4. Statistical Summary Module (Jyeshua Rey L. Velasco)

### 4.1 Implementation

`analytics_viz.R` provides `show_summary_statistics(records)` and its helpers:

- `av_summarize_records()` computes **overall** and **per-program** statistics.
- Reported metrics: **Mean**, **Median**, **Standard Deviation (`sd()`)**, **Highest FinalAverage**, **Lowest FinalAverage**, and **Passing Rate (%)** (percentage of records with `FinalAverage >= 75.00`), plus Passed/Failed counts.
- Edge cases are handled explicitly:
  - **0 records:** prints an informative message and returns without error.
  - **Single-record group (or single record overall):** `sd()` is undefined, so the table displays `N/A` instead of failing.
  - Missing numeric values are excluded per metric; all-missing metrics display `N/A`.
  - Programs are normalized and sorted alphabetically.
- The function invisibly returns a list with `overall` and `by_program` so the statistics can be reused programmatically.

### 4.2 Sample Output (15-Record Shared Dataset)

```text
======================================================
 Summary Statistics
======================================================
--- Overall ---
Records                : 15
Mean FinalAverage      : 83.65
Median FinalAverage    : 82.60
Std. Deviation         : 10.96
Highest FinalAverage   : 98.00
Lowest FinalAverage    : 66.00
Passing Rate (%)       : 66.67% (10 Passed / 5 Failed)

--- By Program ---
 Program Records  Mean Median    SD Highest Lowest Passing Rate
    BSCS       5 85.44  82.60 10.69   97.00  72.80       80.00%
    BSIS       5 84.00  88.80 12.25   98.00  68.00       60.00%
    BSIT       5 81.52  80.20 12.09   95.00  66.00       60.00%
======================================================
```

> **Screenshot placeholders:** `analytics_viz.R` source code and RStudio console output of the overall and per-program summary statistics.

---

## 5. Data Visualization (Jyeshua Rey L. Velasco)

### 5.1 Implementation

`generate_and_save_plots(records, output_dir = "outputs")` creates the output directory if needed and exports two 300-DPI PNG files. It validates the required columns first and returns early with a friendly message when there are 0 records.

1. **Grouped Bar Chart — `outputs/passed_failed_by_program.png`**  
   Counts Passed and Failed records per program using `dplyr::count()`, fills in zero-count Program × Remarks combinations, labels each bar with its count, and uses green/red fills for Passed/Failed.
2. **Scatter Plot — `outputs/attendance_vs_final_average.png`**  
   Plots `AttendanceRate` (x-axis) against `FinalAverage` (y-axis), colour-coded by Remarks, with a linear regression trendline and confidence band from `geom_smooth(method = "lm")`. The trendline is skipped gracefully when there are fewer than two distinct `AttendanceRate` values.

### 5.2 Exported Charts

![Figure 1. Passed vs. Failed students by program (grouped bar chart).](../outputs/passed_failed_by_program.png)

![Figure 2. Attendance rate vs. final average with linear regression trendline.](../outputs/attendance_vs_final_average.png)

> **Screenshot placeholders:** RStudio plot/export confirmation and the two PNG charts uploaded to the shared Drive folder.

---

## 6. Written Insights (Jyeshua Rey L. Velasco)

Based on the 15-record shared test dataset (`sample_student_records.csv`):

1. **Overall performance is above the passing line, but one-third of the records still fail.**  
   The cohort's mean `FinalAverage` is **83.65** and the median is **82.60**, yet the passing rate is only **66.67%** (10 Passed, 5 Failed). The standard deviation of **10.96** and the range from **66.00** (lowest) to **98.00** (highest) show a wide spread: several high performers pull the mean upward while five records fall below the 75.00 threshold. The mean alone therefore hides a sizable failing group.

2. **BSCS performs best and most consistently, while BSIS is the most uneven.**  
   BSCS has the highest mean (**85.44**), the highest passing rate (**80.00%**, 4 of 5), and the smallest standard deviation (**10.69**). BSIT has the lowest mean (**81.52**) and a **60.00%** passing rate, with the dataset's lowest score (**66.00**). BSIS has a similar mean (**84.00**) and passing rate (**60.00%**) to BSIT but the widest spread (**SD 12.25**, range **68.00–98.00**) — its average is pulled up by very high scores while two of its five students fail. The grouped bar chart makes this contrast visible: BSCS shows 4 Passed/1 Failed, while BSIS and BSIT each show 3 Passed/2 Failed.

3. **Higher attendance is strongly associated with higher final averages.**  
   The scatter plot shows a clear upward trend with a Pearson correlation of **r = 0.79** and a regression **R² ≈ 0.63**, meaning attendance explains roughly 63% of the variation in `FinalAverage` in this sample. Every failed record had an attendance rate at or below **89%**, while 9 of the 10 passed records had attendance of **85% or higher**. Because this is a small observational sample, the relationship is correlational rather than proof of causation, but attendance is a strong early-warning indicator for academic risk.

---

## 7. Testing & Verification

| Check | Result |
| --- | --- |
| Load shared 15-record CSV via `load_records_csv()` (integer/Date types restored) | Passed |
| Overall statistics (n = 15, mean 83.65, median 82.60, SD 10.96, passing rate 66.67%) | Passed |
| Per-program statistics for BSCS, BSIS, BSIT | Passed |
| Empty data frame (0 records): friendly message, no error | Passed |
| Single record overall and single-record program groups: `SD` shown as `N/A` | Passed |
| Zero-variance attendance: scatter plot saves without trendline error | Passed |
| Invalid inputs (non-data.frame, missing columns) raise clear errors | Passed |
| Both PNG charts generated in `outputs/` at 300 DPI | Passed |

> **Screenshot placeholder:** RStudio console output of the final end-to-end integration test.

---

## 8. Git Workflow, Pull Requests & Merge Conflict

| Branch | Owner | Status / PR |
| --- | --- | --- |
| `main` | Group integration branch | Contains PR #1 (`AlidioAisaiah` → `main`, merged) |
| `AlidioAisaiah` | Aisaiah Francis G. Alidio | PR #1 merged |
| `FulleroAshley` | Ashley Nicole S. Fullero | PR #2 open at time of writing |
| `NatabaJenPatrick` | Jen Patrick G. Nataba | Pending push/PR |
| `VelascoJyeshua` | Jyeshua Rey L. Velasco | `analytics_viz.R`, charts, report |

**Merge conflict exercise:** Aisaiah and Jen Patrick intentionally edited the same menu title/option-label section of `main.R` on their branches. Aisaiah's PR was merged first; Jen Patrick's branch then produced a merge conflict that was resolved by keeping both intended menu updates.

> **Screenshot placeholders:** GitHub branch list (`main` + all four member branches); merge conflict diff; resolved PR and updated `main` history; final merged PRs.

---

## 9. Presentation & Live Demo

**Video link:** [Google Drive — R_FINAL_vids](https://drive.google.com/drive/folders/1S1RsHtzmoH-XhsQXgVZlDNM2xQm-Q4Uy?usp=sharing)

| Order | Speaker | Duration | Segment |
| ---: | --- | --- | --- |
| 1 | Aisaiah Francis G. Alidio | ~1:00 min | Group intro, objective, architecture, schema, CSV setup |
| 2 | Ashley Nicole S. Fullero | ~1:30 min | Create/Read & validation walkthrough; live demo |
| 3 | Jen Patrick G. Nataba | ~2:00–3:00 min | Filter/Update/Delete walkthrough; live demo |
| 4 | Jyeshua Rey L. Velasco | ~2:00 min | Summary statistics, `ggplot2` charts, insights |

> **Screenshot placeholder:** presentation call screenshot.

---

## 10. Member Contributions

| Member | Contribution | Share |
| --- | --- | ---: |
| Aisaiah Francis G. Alidio | Project lead, `main.R`, CSV persistence, integration, Git workflow, merge-conflict resolution | 25% |
| Ashley Nicole S. Fullero | `crud_create_read.R` (validation, Create, Read) and shared test dataset | 25% |
| Jen Patrick G. Nataba | `crud_filter_update_delete.R` (Filter, Update, Delete) and merge-conflict participation | 25% |
| Jyeshua Rey L. Velasco | `analytics_viz.R` (statistics and `ggplot2` charts), insights, final report assembly | 25% |

---

## Appendix A — Required Screenshots Checklist

- [ ] `main.R` source code; CSV Save/Load console output; exported CSV contents
- [ ] `crud_create_read.R` source code; empty-table view, invalid input rejection, add record, view all
- [ ] `crud_filter_update_delete.R` source code; filter by Program/Remarks, update with status flip, delete with confirmation, invalid ID
- [ ] `analytics_viz.R` source code; overall and per-program summary statistics console output; both exported PNG charts
- [ ] GitHub branch list (`main` + 4 member branches); PR list; merge conflict diff and resolution evidence
- [ ] Presentation video link and presentation call screenshot

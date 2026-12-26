# Recorded results

These CSVs preserve the aggregate evidence described in the [validation document](../../docs/validation.md). I use them as reference material for regression testing, not as a substitute for the original query output.

| File | Scope |
|---|---|
| `final-regression-summary.csv` | Recorded counts for V01, V02, V05, V06, V15, V16 and V18; no total row to avoid double counting |
| `data-quality-exceptions-v16.csv` | All 36 recorded V16 checks; rates recalculated from the transcribed counts and populations |
| `performance-benchmark-runs.csv` | All 50 recorded DAX Studio runs, transcribed from screenshots |
| `performance-benchmark-summary.csv` | Descriptive statistics calculated from those runs |
| `baseline-row-counts.csv` | Eight expected and recorded table counts |
| `source-reconciliation-summary.csv` | Nineteen previously documented raw-CSV and model comparisons; duration statistics rounded to nine decimal places |
| `logistics-populations.csv` | Timestamp eligibility, negative intervals, and valid sample sizes; other exclusions for delivery are six non-delivered orders |
| `trend-validation-summary.csv` | Recorded V17 and V18 scenario counts; the V18 rows overlap the final-regression summary |

These files are transcriptions from the documented prior checks, not original engine exports. The revised V16 and V14 benchmark files reflect the subsequent recorded executions; they are transcriptions rather than native exports. The benchmark is not part of the pass/fail regression count. The independent raw-CSV checks and model results were reported separately; the source reconciliation summary does not imply independent validation of all measures. A blank or unavailable result is not replaced with a fabricated value. See the main document for interpretation, including financial exceptions and precision differences.

For a future run, save the original result sets separately (subject to the data license and privacy requirements) and record the query version and environment in the revalidation log.

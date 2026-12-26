# Validation & Quality Assurance

[Back to project overview](../README.md) · [Data cleaning](data-cleaning.md) · [DAX measures](dax-measures.md)

## 1. What I wanted to validate

I kept three questions separate throughout this project: is there an error in my calculation, a problem in the source records, or a limitation in what I can conclude from the model?

For example, the financial reconciliation passes even though payments exceed merchandise sales plus freight by R$ 165,318.88. That is not a clean accounting result. It means the calculation identifies the difference consistently. I would not remove records or force a reconciliation to zero without evidence explaining the difference.

## 2. How I checked the model

I used the saved DAX queries (V01–V21), the recorded Power BI DAX Query View results, selected Python checks of the raw CSVs, and report-level inspections. These are different kinds of evidence: a source check does not execute the DAX engine, and a correct aggregate does not prove that every visual interaction works.

The final numerical regression was completed before the last visual-only adjustments. I did not change the semantic-model calculations during those adjustments. The interaction document reflects the published template configuration; this static check does not replace runtime testing.

### Test classification

| Result | Interpretation |
|---|---|
| PASS | The observed result satisfies the expectation and tolerance defined by that check. |
| FAIL | The result violates an assertion or an expected nonblank result is missing. |
| INFO / Diagnostic | An exception, diagnostic observation or reference value that is not itself a failed assertion. |
| CHANGED / UNCHANGED | An impact-assessment result, not a pass/fail conclusion. |
| Not revalidated | A workload or check exists, but its latest execution evidence is not established here. |

I use exact equality for integer counts, normally R$ 0.01 for monetary reconciliations, and smaller numerical tolerances for ratios and durations. Where a blank is the expected result, the test checks that explicitly. I do not widen tolerances simply to obtain a PASS.

## 3. Validation suite inventory

The query IDs below refer to actual saved DAX files. Some return assertions; others return diagnostics or a workload for further testing. I do not add their structural counts to the final regression total.

| ID | Saved query / actual scope | Structure | Recorded evidence |
|---|---|---|---|
| V01 | Baseline Row Count Validation | Eight table counts | Final: 8 matching counts |
| V02 | Baseline Measure Validation | Ten raw-aggregate comparisons | Final: 10 PASS |
| V03 | Cross-KPI Consistency Validation | 34 assertions covering coverage, shares, classifications and KPI formulas | Definition inspected; no separate final-run count asserted |
| V04 | Filter Propagation Validation | 36 assertions for date, customer, product, seller, status and review filters | Definition inspected; no separate final-run count asserted |
| V05 | Financial Reconciliation Validation | 29 order-level and aggregate checks/diagnostics | Final: 20 PASS, 9 INFO |
| V06 | Time Intelligence Validation | 37 calendar, comparison, cumulative, rolling and alternative-date checks | Final: 32 PASS, 5 INFO |
| V07 | Statistical Validation | 16 logistics statistics and population assertions | Recorded corrected run: 16 PASS |
| V08 | Edge Case & Data Integrity Validation | 42 checks for empty context, integrity and exceptions | Recorded corrected run: 38 PASS, 4 INFO |
| V09 | Business Logic Validation | 28 customer, geographic, delivery, satisfaction and ranking assertions | Definition inspected; no separate final-run count asserted |
| V10 | Financial Discrepancy Root Cause Analysis | Diagnostic grouping by order status and discrepancy category | Diagnostic, not a binary test suite |
| V11 | Delivery Timestamp Anomaly Analysis1 | Diagnostic negative-duration and missing-date counts by status | Findings documented; no binary result count assigned |
| V12 | Logistics Anomaly Impact Assessment | Four duration populations and corrected-average checks | Recorded corrected run: 4 PASS |
| V13 | Filter Context Corrective Impact Assessment | 21 current-versus-candidate comparisons | CHANGED/UNCHANGED diagnostic; no blanket PASS claim |
| V14 | Performance Validation | Five benchmark query workloads | 50 recorded DAX Studio runs; separate performance baseline |
| V15 | Final Quality Assurance | 35 baseline and classification checks | Final: 35 PASS |
| V16 | Data Quality Exceptions | 36 exception checks (21 baseline, 15 invariant) | Revised query: 36 PASS |
| V17 | Monthly Data Coverage Assessment | Four EVALUATE blocks: two coverage inventories, monthly flags and date-context checks | Recorded: 36 monthly checks + 12 context checks PASS; two diagnostic result sets |
| V18 | Sales Trend Measures Validation | Four EVALUATE blocks covering six logical scenarios | Final: 158 PASS, 3 diagnostic rows |
| V19 | Measure Metadata & Visibility | Two composite metadata/naming checks | Recorded: both PASS |
| V20 | Column Metadata & Visibility | One inventory and four composite checks | Recorded: all four PASS |
| V21 | Relationship Validation | One inventory, one metadata assertion and 11 referential integrity checks | Recorded: metadata PASS and 11/11 integrity PASS |

I replaced the earlier regression-style V16 with a dedicated exception query and executed it in DAX Query View. V14 was benchmarked separately in DAX Studio; the timings are not pass/fail assertions. V18 combines cases 4–6 in its fourth EVALUATE block.

## 4. Final regression results

The original final smoke test covered V01, V02, V05, V06, V15 and V18 before the last report-only adjustments. I subsequently ran the revised V16. The table combines these recorded results, not a single simultaneous rerun.

| Suite | PASS | INFO / Diagnostic | FAIL | Total |
|---|---:|---:|---:|---:|
| V01 — Row count | 8 | 0 | 0 | 8 |
| V02 — Baseline measures | 10 | 0 | 0 | 10 |
| V05 — Financial reconciliation | 20 | 9 | 0 | 29 |
| V06 — Time intelligence | 32 | 5 | 0 | 37 |
| V15 — Final regression | 35 | 0 | 0 | 35 |
| V16 — Data quality exceptions | 36 | 0 | 0 | 36 |
| V18 — Sales trend | 158 | 3 | 0 | 161 |
| **Total** | **299** | **17** | **0** | **316** |

The unit of counting is a recorded check or diagnostic result: V01 contains row counts compared externally against the agreed baseline, V18 includes both individual measure assertions and composite date-selection checks, and baseline controls are repeated in several suites. These are not 316 independent test cases. The 17 informational/diagnostic results are not failed assertions and do not imply that the underlying exceptions were resolved.

### Baseline table counts (V01)

| Table | Expected | Recorded actual |
|---|---:|---:|
| FactOrders | 99,441 | 99,441 |
| FactOrderItems | 112,650 | 112,650 |
| FactPayments | 103,886 | 103,886 |
| FactReviews | 99,224 | 99,224 |
| DimCustomers | 99,441 | 99,441 |
| DimProducts | 32,951 | 32,951 |
| DimSellers | 3,095 | 3,095 |
| DimDate | 1,096 | 1,096 |

Row-count stability is a regression control, not proof that every source field remained unchanged. V02 compares ten measures with direct model aggregates; the observed results also match the previously recorded baseline. V15 adds fixed numerical references and classification completeness checks.

## 5. Independent source-level reconciliation

I wanted a reference outside the model as well. Selected benchmarks were recalculated from the raw CSVs in Python, using integer centavos for money. Items and payments were aggregated separately by `order_id`, then joined to the order population. Missing financial components were treated as zero for reconciliation only; the source records remained unchanged.

| Benchmark | Raw CSV calculation | Recorded model result |
|---|---:|---:|
| Merchandise sales (BRL) | 13,591,643.70 | 13,591,643.70 |
| Freight (BRL) | 2,251,909.54 | 2,251,909.54 |
| Payments (BRL) | 16,008,872.12 | 16,008,872.12 |
| Net discrepancy (BRL) | 165,318.88 | 165,318.88 |
| Absolute order-level discrepancy (BRL) | 166,007.36 | 166,007.36 |
| Financially matched orders | 98,365 | 98,365 |
| Financially discrepant orders | 1,076 | 1,076 |
| Orders without items | 775 | 775 |
| Orders without payments | 1 | 1 |
| Orders without reviews | 768 | 768 |
| Distinct customers | 96,096 | 96,096 |
| Repeat customers | 2,997 | 2,997 |
| Delivered orders | 96,478 | 96,478 |
| On-time delivered orders | 89,936 | 89,936 |
| Late delivered orders | 6,534 | 6,534 |
| Eligible delivery-duration population | 96,470 | 96,470 |
| Mean delivery duration (days) | 12.558217098 | 12.558217098 |
| Median delivery duration (days) | 10.217476852 | 10.217476852 |
| 90th percentile delivery duration (days) | 23.096377315 | 23.096377315 |

The displayed duration statistics are rounded to nine decimal places for comparison. The raw computation uses elapsed seconds divided by 86,400 and linear percentile interpolation. Delivery punctuality compares the calendar dates of actual and estimated delivery for delivered orders; eight delivered orders lack actual delivery dates. The independent checks above establish agreement for these selected results, not independent validation of all 91 measures or all filter contexts.

### Financial reconciliation logic (V05, V10)

For each order:

`Net discrepancy = Payments − Merchandise sales − Freight`

Orders are classified as matched when the absolute difference is at most R$ 0.01. Otherwise they are classified as discrepant. The sum of absolute order-level differences is calculated separately from the net sum, because positive and negative differences can offset each other.

The recorded V05 output includes 1,036 positive and 40 negative out-of-tolerance differences, with R$ 165,662.09 and −R$ 342.54 respectively. Differences within tolerance contribute a net −R$ 0.67. The maximum absolute difference is R$ 3,782.19. These are diagnostic findings; no accounting explanation is inferred solely from the transaction records.

## 6. Exception management and corrective decisions

### Logistics duration eligibility (V07, V08, V11, V12, V15)

Negative durations were investigated by timestamp pair rather than handled through blanket row deletion. The valid duration measures exclude missing timestamps and negative elapsed durations as applicable. Delivery-duration statistics additionally require delivered status.

| Duration | Records with both timestamps | Negative intervals | Other exclusions | Valid sample |
|---|---:|---:|---:|---:|
| Approval | 99,281 | 0 | 0 | 99,281 |
| Dispatch | 97,658 | 166 | 0 | 97,492 |
| Processing | 97,644 | 1,359 | 0 | 96,285 |
| Shipping | 96,475 | 23 | 0 | 96,452 |
| Delivery | 96,476 | 0 | 6 non-delivered orders | 96,470 |

These figures were reproduced from the raw timestamp pairs. Counts refer to intervals, not necessarily distinct affected orders across stages. Missing timestamps are excluded before the interval counts above. Eight delivered orders without actual delivery timestamps remain in delivered counts, but cannot contribute to delivery-duration or punctuality calculations.

### Revising the delivery-duration baseline

When I corrected the delivery-duration population, I found that V15 still contained the earlier median and P90 references. I revised those references only after checking the intended population, not just because an assertion had failed.

| Measure | Previous reference | Revised reference |
|---|---:|---:|
| MedianDeliveryDays | 10.21775462962978 | 10.217476851852552 |
| P90DeliveryDays | 23.097604166669043 | 23.096377314814166 |
| AverageDeliveryDays | Not a separate assertion | 12.558217098052003 |

I kept the existing 0.0001-day tolerance for the median and P90 and used the same tolerance for the added mean assertion. The 35 checks subsequently passed. The category-share sum of 0.9999999999999997 differs from one by about 3.33 × 10⁻¹⁶, which is within the defined tolerance.

### Date and record completeness

| Finding | Count | Interpretation |
|---|---:|---|
| Missing approval timestamps | 160 | Event not recorded; retained |
| Missing carrier timestamps | 1,783 | Event not recorded; retained |
| Missing actual delivery timestamps | 2,965 | Includes undelivered orders and eight delivered orders |
| Missing estimated delivery timestamps | 0 | No missing values observed |
| Zero-value payment records | 9 | Retained; zero is not automatically an invalid transaction |

The final V06 calendar checks confirmed continuity, uniqueness, boundaries and date coverage of the 1,096-day calendar. Missing event dates are reported separately from out-of-calendar dates. The full calendar extends beyond the last recorded purchase by 75 days; unfiltered rolling sales measures can therefore correctly return BLANK for the final date context.

## 7. Sales trend validation (V17–V18)

Monthly sales comparisons require a consistent analytical population. The eligibility rule uses the presence of at least one recorded order item on every calendar day and requires the full month to be visible in the selected date context. It is a coverage proxy, not proof of complete transaction capture. This rule is evaluated globally for month eligibility, rather than requiring every state or status to have recorded items every day.

The eligible sales and AOV interval is February 2017–July 2018 (18 months). Comparable prior-year months exist only from February–July 2018 (six months). Partial months remain available to aggregate KPI measures but are excluded from the dedicated trend measures.

| Scenario | Recorded result |
|---|---|
| V17 — Monthly eligibility flags | 36/36 PASS |
| V17 — Full-month context tests | 12/12 PASS |
| V18.1 — 36 months × 3 trend measures | 108/108 PASS |
| V18.2 — 15 February–20 June 2018 | 5/5 composite checks PASS |
| V18.3 — Numerical precision | Three diagnostic rows |
| V18.4 — São Paulo, all order statuses | 15/15 PASS |
| V18.5 — All states, delivered status | 15/15 PASS |
| V18.6 — São Paulo, delivered, partial dates | 15/15 PASS |

The partial date selection returns trend values only for March, April and May 2018. Prior-year comparison intentionally replaces the current date context while preserving relevant non-date filters.

### Numerical precision in average order value

The partial-date test initially failed because the model returned four-decimal AOV values while the reference used double precision. I compared both representations for March, April and May 2018. The largest absolute difference was R$ 0.000018172647 in April; all three model values matched the four-decimal reference. I aligned the V18.2 reference to that representation, leaving the measure expressions and tolerances unchanged. All five composite checks then passed. This observation applies to the contexts tested, not to every numerical calculation in the model.

## 8. Model metadata and integrity (V19–V21)

| Control | Recorded result |
|---|---|
| Measures / descriptions / display folders | 91 / 91 / 91 |
| Visible / hidden measures | 84 / 7 |
| Previous measure name `pAverageOrderValue` | 0 matches; new name `AverageOrderValue` present once |
| User columns / described columns | 80 / 80 |
| Visible / hidden user columns | 62 / 18 |
| System row-number columns | 15, all hidden |
| Business columns with no default aggregation | 73 / 73 |
| Expected sort mappings | 5 / 5 |
| Relationships | 11, including 7 active and 4 inactive |
| Cardinality and filtering configuration | Many-to-one, single direction as expected |
| Nonblank distinct foreign keys without references | 0 across all 11 tested relationship endpoints |

V19 confirmed that renaming the AOV measure did not change its result. During V20, the metadata query initially returned old description counts even though the new descriptions were visible in Model View; saving and reopening Power BI resolved the discrepancy. I did not establish the root cause. The V21 integrity tests count distinct nonblank orphan keys, not affected fact rows or null keys. Metadata coverage alone does not prove the correctness of a business definition.

## 9. Report-level quality assurance and release boundaries

I inspected all eight report pages, compared key values and checked selected slicer and visual behaviors. The map initially failed to load but later worked. I checked state placement, the São Paulo sales tooltip and two slicer scenarios; the original loading failure was not diagnosed and could recur.

After numerical regression, I refined the report interactions: product and payment selections no longer imply unsupported filter paths, the detailed sales trend avoids incompatible tooltips, state rankings retain a comparison context, and the data-coverage chart remains a fixed reference. These were visual changes rather than DAX changes. The [interaction documentation](visual-interactions.md) distinguishes the saved configuration from the subsequent settings and identifies scenarios that still need a fresh runtime test.

The recorded tests support the reported calculations and selected report scenarios, not every possible interactive selection. The revised V16 returned 36/36 PASS, including nonzero known exceptions; the [row-level check results](../validation/results/data-quality-exceptions-v16.csv) preserve populations and rates. The [performance benchmark](performance-benchmark.md) records 50 local query executions separately, without a predefined pass/fail threshold or visual rendering measurement.

## 10. Revalidation procedure

When a source file, transformation, relationship or measure changes, use the following procedure:

1. Preserve the previously validated baseline and identify the affected data grain, calculations and filter paths.
2. Refresh the model with the intended data-source parameter and run V01 and V02 to check baseline structure and aggregates.
3. Run the affected domain suites, including relevant diagnostics; rerun V05, V06, V15, V16 and V18 for a broad regression check.
4. Run V19–V21 after metadata, naming or relationship changes. Use V17 if the date calendar or trend-eligibility rule changes.
5. Inspect failures individually. Reconcile differences against the source records or an independent calculation before changing any reference value.
6. Check affected report pages and interaction scenarios, restore default slicer states, and save the report.
7. Preserve the query version, actual output, tolerance, environment and reason for each deliberate correction. Retain prior results rather than overwriting the audit trail.

I use `validation/queries/` for query definitions, `validation/results/` for execution evidence, `validation/archive/` for superseded results, and `validation/revalidation/` for reruns. These folders define the intended organization; not every historical result is archived. V15 is the main final regression suite; revised V16 checks documented exceptions and invariants. Repeat the five V14 workloads under comparable conditions when evaluating performance changes.

Related documentation: [Dataset](dataset.md), [Data Cleaning](data-cleaning.md), [Data Dictionary](data-dictionary.md), [Semantic Model](semantic-model.md), and [DAX Measures](dax-measures.md).

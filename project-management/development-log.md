# Development Log

[Project brief](README.md) · [Decision log](decision-log.md)

This is a retrospective record of the development work, organized by the order in which the main deliverables took shape. It is not a timesheet or a dated baseline schedule; I did not keep a complete record of planned and actual hours. Several stages overlapped as I found issues in the report and returned to the calculations or source records.

| Phase | Work and review outcome | Evidence |
|---|---|---|
| 1. Understand the source | I inspected the nine CSVs, identified the business grain of each table, checked logical keys and investigated missing records and duplicate observations. | [Dataset](../docs/dataset.md) |
| 2. Prepare the data | I standardized types and text, built a postal-prefix lookup and completed product category translations. I retained transaction records even when related information was absent. | [Data cleaning](../docs/data-cleaning.md) |
| 3. Build the model | I kept orders, items, payments and reviews at their own grains, connected the dimensions and created a common date table. I checked the active and inactive relationships before relying on date and filter calculations. | [Semantic model](../docs/semantic-model.md) |
| 4. Define the metrics | I developed the sales, delivery, customer, satisfaction and time-intelligence measures. I organized them by subject, documented their definitions and separated diagnostic measures from business KPIs. | [DAX measures](../docs/dax-measures.md) |
| 5. Build the report | I developed eight pages with consistent formatting, navigation, analytical visuals and slicers. I reviewed their interactions against the model rather than assuming every visual should filter every other visual. | [Dashboard gallery](../docs/dashboard-gallery.md), [Interactions](../docs/visual-interactions.md) |
| 6. Revisit and validate | I investigated unexpected values, revised affected duration calculations and introduced a specific eligibility rule for detailed sales trends. I reran numerical regression checks and inspected model metadata and representative report behavior. | [Validation](../docs/validation.md) |
| 7. Prepare handover | I documented the business findings and limitations, extracted the M and DAX code, and prepared the repository structure and instructions for a local refresh. The final release checks are kept separately. | [Setup guide](../docs/setup-guide.md), [Release checklist](release-checklist.md) |

## What changed during review

The biggest change was not a new chart. It was becoming more precise about which records belonged in each calculation.

For delivery durations, I found that an order could have a valid business status but an invalid interval between recorded events. I kept those records in the order population and restricted the relevant duration calculations instead. For financial reconciliation, I kept the discrepancies visible and checked whether the model identified them consistently. Neither issue justified changing the underlying business history to obtain a cleaner KPI.

The sales trend required another distinction. A month can have sales without having sufficient coverage for the comparison I intended to make. I therefore introduced separate trend measures based on a full-month coverage rule, leaving the general sales measures available for other analyses.

I also revised report interactions when a selection could affect one part of a KPI but not the other. In several cases, the better solution was to keep a reference visual independent rather than change the relationship direction of the whole model.

## Review outcome

The original regression and subsequent dedicated exception check returned 299 passed checks, 17 informational or diagnostic results and no failed checks. The 316 results include repeated controls and composite checks; they are not 316 independent test cases. The original regression preceded the last report-only refinements. I also recorded 50 local DAX Studio executions across five workloads, retaining the timing variability rather than discarding inconvenient observations. See the [performance benchmark](../docs/performance-benchmark.md). These results support the scenarios tested, not every possible filter selection or a future deployment.

The final report includes 99,441 orders, 91 measures and eight pages. I treat this as the analytical baseline. Any subsequent change to the source, model, calculations or report interactions should be reviewed against the corresponding evidence rather than assumed to be equivalent.

## What I would change in a future project

I would establish a written KPI acceptance matrix earlier, record a versioned source manifest and retain machine-readable validation outputs after each significant revision. I would also record the hardware and software versions alongside the query timings and test report distribution on a separate installation. These would make it easier to distinguish a design change from a regression and reduce the effort needed to review the next release.

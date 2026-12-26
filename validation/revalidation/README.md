# Revalidation procedure

Use this procedure after changes to the source files, Power Query logic, model relationships, DAX measures or report configuration.

1. Record the model version, source snapshot, Power BI version and reason for the change. Preserve the previous baseline.
2. Refresh with the intended `pDataFolder` value and check V01 and V02. Do not replace baseline values simply because a comparison fails.
3. Run the affected domain checks, then the broad regression (V05, V06, V15, V16, V18). Run V17 for calendar or trend changes; run V19–V21 for model metadata or relationship changes.
4. Review each failure or diagnostic in its own context. Where appropriate, compare against the raw records or an independently calculated expectation. Preserve the tolerance and document any deliberate revision.
5. Inspect affected pages and visual interactions, restore default slicers and save the report. The [interaction document](../../docs/visual-interactions.md) describes the intended behaviors.
6. Retain the actual outputs, query version and conclusions in a dated run folder. Keep record-level exports private unless redistribution is permitted. The execution log below is blank by design; no future run is claimed.

Use `execution-log-template.csv` to record one row per suite or result set. For a query without binary assertions, leave pass/fail counts blank and describe its diagnostic scope. For performance changes, repeat the five V14 workloads individually in DAX Studio with five cold and five warm runs each. Record hardware, versions and background activity; retain the run-level timing results. Compare with the [performance benchmark](../../docs/performance-benchmark.md), not an assumed SLA.

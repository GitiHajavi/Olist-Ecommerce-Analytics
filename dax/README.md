# DAX source code

I keep the DAX expressions outside the Power BI file so that the calculation logic can be reviewed without opening the report. I organized the measures by their home tables in the model rather than by dashboard page, since many measures are reused across pages.

| File | Model table | Measures |
|---|---|---:|
| [m01-sales-and-revenue.dax](m01-sales-and-revenue.dax) | M01 - Sales & Revenue | 18 |
| [m02-order-performance.dax](m02-order-performance.dax) | M02 - Order Performance | 12 |
| [m03-logistics-and-delivery.dax](m03-logistics-and-delivery.dax) | M03 - Logistics & Delivery | 18 |
| [m04-customer-behavior.dax](m04-customer-behavior.dax) | M04 - Customer Behavior | 8 |
| [m05-customer-satisfaction.dax](m05-customer-satisfaction.dax) | M05 - Customer Satisfaction | 10 |
| [m06-time-intelligence.dax](m06-time-intelligence.dax) | M06 - Time Intelligence | 19 |
| [m07-kpi-validation.dax](m07-kpi-validation.dax) | M07 - KPI Validation | 6 |
| **Total** | | **91** |

[dim-date.dax](dim-date.dax) contains the calculated calendar table and its 17 calculated columns. I included these because the date range, chronological sorting and full-month eligibility are part of the calculation design, not just report formatting.

## How to read or reuse these expressions

The files are source listings, not standalone DAX queries. Each named assignment in a measure file is an individual definition to use with **New measure** in Power BI Desktop. Do not paste an entire file into the measure editor or DAX Query View. The expressions assume that the source tables, column names and relationships already exist in the semantic model.

If rebuilding the model manually:

1. Import and transform the source data, following the [data cleaning documentation](../docs/data-cleaning.md).
2. Create `DimDate` with **New table**, and add its calculated columns individually. Create the date relationships before adding `IsSalesTrendEligibleMonth`, since its calculation depends on purchase-date filter propagation. Apply the sort-by-column settings, hierarchy and other metadata described in the [data dictionary](../docs/data-dictionary.md) and [semantic model](../docs/semantic-model.md).
3. Create the seven measure-hosting tables, using the exact model table names listed above. The saved definition for each is `ROW("Column", BLANK())`; hide the placeholder `Column` and leave the table disconnected.
4. Add measures in dependency order, starting with base counts and sums. The file order is an organizational choice, not a dependency order. Some measures reference measures in other files.
5. Apply the original display folders, descriptions, format strings and visibility settings from the [measure catalog](../docs/dax-measures.md). The catalog also identifies the seven hidden helper measures.
6. Check the results against the [validation documentation](../docs/validation.md).

## Scope

I kept the original model names and expressions, including historical names such as `AverageRevenuePerCustomer`. The catalog explains their precise business meanings and any restrictions on filter context. No DAX calculations were redesigned for this export. The files contain expressions, not complete model metadata or embedded transaction records. The listings were checked against the saved model definitions and the documented measure catalog; they have not been executed as a fresh model build.

For the complete report setup, see the [setup guide](../docs/setup-guide.md). Dataset attribution and usage terms are covered in the [data license](../DATA-LICENSE.md).

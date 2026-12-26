# Setup & Reproducibility Guide

[Back to the project overview](../README.md) · [Dashboard gallery](dashboard-gallery.md)

I built this report so that someone reviewing my work can do more than look at screenshots. I distribute a Power BI template (PBIT) rather than my local PBIX with imported data. The template contains the model definition, transformations, measures and report design. Load the original CSVs to reproduce the report, or use the dashboard gallery to review its appearance without loading data.

## 1. What you need

| Requirement | Purpose |
|---|---|
| Power BI Desktop on Windows | Open the PBIT, refresh the model and run DAX queries |
| The project repository | Report, documentation and available implementation files |
| Nine original Olist CSV files | Required to load and refresh the public template |
| Internet access | Download the dataset and render the geographic map, where supported |

The report was developed in Power BI Desktop. Use a version that supports the saved report and DAX Query View; an older Desktop version may not open all report features correctly. Python, a database server and a Power BI Service workspace are not required to refresh this local CSV-based model.

- [Power BI Desktop](https://www.microsoft.com/en-us/download/details.aspx?id=58494)
- [Original Olist dataset on Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)
- [Data license and attribution](../DATA-LICENSE.md)

## 2. Open the public template

1. Download or clone the repository from GitHub. If you download a ZIP, extract it first.
2. Prepare the nine CSV files as described in Section 3 before opening the template.
3. Open `power-bi/brazil.pbit` in Power BI Desktop. The exported parameter `pDataFolder` has no default path. When prompted, supply the absolute path to your `data/raw/` directory and load the model. If you need to set the parameter manually, follow Section 4.
4. Compare the refreshed figures with the baseline in Section 6. Save a separate local PBIX if you want to keep the imported data and explore the eight pages.
5. Use the [dashboard gallery](dashboard-gallery.md) as a visual reference. Clear selections and restore the full date range before comparing the headline KPIs.

If you are only interested in the business conclusions, start with [Business Insights](business-insights.md). The remaining steps are for reproducing the model or investigating its calculations.

## 3. Prepare the source files

Download the original Brazilian E-Commerce Public Dataset by Olist from Kaggle and extract the nine CSVs directly into the repository's `data/raw/` folder. Keep the original filenames and column headers. The public repository contains instructions rather than a second copy of the CSVs.

```text
Olist-Ecommerce-Analytics/
├── data/
│   └── raw/
│       ├── olist_customers_dataset.csv
│       ├── olist_geolocation_dataset.csv
│       ├── olist_order_items_dataset.csv
│       ├── olist_order_payments_dataset.csv
│       ├── olist_order_reviews_dataset.csv
│       ├── olist_orders_dataset.csv
│       ├── olist_products_dataset.csv
│       ├── olist_sellers_dataset.csv
│       └── product_category_name_translation.csv
└── power-bi/
    └── brazil.pbit
```

I recommend leaving the CSVs unchanged. In particular, opening and resaving them in a spreadsheet application may change postal prefixes, timestamps, character encodings or quoted text. The Power Query definitions already specify the import settings and transformations. The [dataset inventory](dataset.md) lists the source row counts and keys for comparison.

## 4. Point the model to your local data folder

The saved model uses a required text parameter called `pDataFolder`. The template leaves it unset; supply your own absolute Windows path to the folder holding the CSVs. If Power BI has already prompted for the path and loaded the data, you do not need to repeat these steps.

1. In Power BI Desktop, open **Home → Transform data**.
2. In Power Query Editor, open **Home → Manage Parameters → Manage Parameters**, then select `pDataFolder`. You can also select the parameter directly in the Queries pane.
3. Set its current value to the absolute path of your `data/raw` folder, for example:

   ```text
   C:\Projects\Olist-Ecommerce-Analytics\data\raw
   ```

4. Enter the directory itself, not an individual CSV filename. The M expressions append the filename to `pDataFolder`, so no trailing backslash or surrounding quotation marks are needed in the parameter field.
5. Select **Close & Apply**. Allow Power BI to load the changes; if needed, use **Home → Refresh** in the main report window. Review any source errors before relying on the refreshed figures.
6. Save a separate local copy if you want to preserve the originally downloaded report.

For example, the orders query resolves the source through the following path expression:

```powerquery
File.Contents(pDataFolder & "\olist_orders_dataset.csv")
```

The parameter is the only source-folder setting that should need to change for the existing CSV layout. If prompted for source permissions or privacy settings, choose settings appropriate to the local files and your organization's policies. There is no need to disable security controls to reproduce the model.

## 5. What the refresh does

Power Query imports the original files, applies the saved data types and standardization rules, prepares the geolocation and category translation lookups, and enriches the customer, seller and product dimensions. The loaded fact tables retain their transaction-level grains. `DimDate` is calculated in the model, and its date range follows the saved calendar definition.

The M queries, DAX expressions and relationship settings in the template are the implementation. The accompanying [data cleaning](data-cleaning.md), [semantic model](semantic-model.md) and [DAX measure](dax-measures.md) documents explain those choices; they are not extra scripts you need to execute before refresh. Likewise, geolocation and translation are preparation queries, not additional loaded fact tables.

I would not create new relationships or change filtering directions merely to make a visual respond differently. The model's single-direction relationships and inactive event-date relationships are intentional.

## 6. Compare the refreshed model with the baseline

These reference values are from the original historical snapshot in the full-dataset context, not targets that a different dataset version must satisfy.

### Table counts

| Model table | Expected rows |
|---|---:|
| `FactOrders` | 99,441 |
| `FactOrderItems` | 112,650 |
| `FactPayments` | 103,886 |
| `FactReviews` | 99,224 |
| `DimCustomers` | 99,441 |
| `DimProducts` | 32,951 |
| `DimSellers` | 3,095 |
| `DimDate` | 1,096 |

The date table spans 1 January 2016 through 31 December 2018. The remaining seven model tables host measures; they are not additional business populations.

### Numerical reference

| Measure | Expected result |
|---|---:|
| `[TotalOrders]` | 99,441 |
| `[TotalSales]` | R$ 13,591,643.70 |
| `[TotalPayments]` | R$ 16,008,872.12 |
| `[TotalFreight]` | R$ 2,251,909.54 |
| `[TotalCustomers]` | 96,096 |
| `[TotalItemsOrdered]` | 112,650 |
| `[AverageOrderValue]` | R$ 136.68 (displayed) |
| `[OrderDeliveryRate]` | 97.02% (displayed) |
| `[AverageReviewScore]` | 4.09 (displayed) |

For a quick check, open DAX Query View, create a new query and run:

```dax
EVALUATE
ROW(
    "Orders", [TotalOrders],
    "Sales", [TotalSales],
    "Payments", [TotalPayments],
    "Freight", [TotalFreight],
    "Customers", [TotalCustomers],
    "Items", [TotalItemsOrdered],
    "Average Order Value", [AverageOrderValue],
    "Delivery Rate", [OrderDeliveryRate],
    "Average Review Score", [AverageReviewScore]
)
```

This evaluates the measures without report slicer selections. The delivery rate is a decimal ratio in DAX; convert it to a percentage for comparison with the report. Compare underlying numbers rather than the rounded millions or thousands shown on the cards. Use exact counts and the documented monetary tolerances where applicable.

If these values differ, investigate the source files, refresh errors and model version before changing any measure or reference value.

## 7. Run the validation queries

The project includes a set of DAX validation definitions identified by their saved query names (V01–V21). Open the saved queries in DAX Query View if available in the opened model, or copy the corresponding exported `.dax` files from `validation/queries/` provided in the repository. Run them against the open model.

I would begin with these suites, in this order:

| Suite | Why I run it |
|---|---|
| V01 — Baseline Row Count | Confirm the imported table populations |
| V02 — Baseline Measure | Compare headline measures with direct aggregates |
| V05 — Financial Reconciliation | Check that financial discrepancies are represented consistently |
| V06 — Time Intelligence | Verify date logic and alternative event-date contexts |
| V15 — Final Quality Assurance | Compare the model with fixed numerical references |
| V16 — Data Quality Exceptions | Compare documented exception counts and invariants |
| V18 — Sales Trend Measures | Test monthly eligibility, partial selections and year-over-year comparisons |

Some files contain multiple `EVALUATE` blocks. Review each result set rather than treating the first output grid as the entire suite. The original six-suite regression and subsequent revised V16 run contain 299 passed checks, 17 informational or diagnostic results and no failures across these seven suites. This is a reference for the original model, not a promise that another environment will return identical results.

In particular, the net financial discrepancy of R$ 165,318.88 is an expected source-level finding, not a value to force to zero. The [validation documentation](validation.md) explains the individual tests, their tolerances and what an informational result means. For relationship or metadata changes, also run V19–V21.

## 8. Check the report after refresh

Once the numerical checks agree, I would verify a few report behaviors before using the refreshed file:

- On Executive Overview, compare the unfiltered cards with the numerical baseline and then select a smaller date range.
- On Sales & Revenue, select part of a month. The dedicated sales-trend measures should not present an incomplete selected month as a full monthly observation; aggregate KPIs still reflect the selected records.
- On Product & Seller Performance, change a product category or seller and check that the item-level metrics follow the intended filter context.
- On Geographic Analysis, test the purchase-date slicer and customer-state slicer separately. The state slicer is intended to affect only the KPI cards, preserving the geographic comparison visuals.
- On Data Quality & Reliability, select an order status and confirm that the full-dataset record-coverage reference remains unchanged.

See [Visual Interactions](visual-interactions.md) for the complete intended interaction behavior. Clear selections and return to the default Executive Overview before saving a presentation copy.

## 9. Common problems

| Symptom | What to check |
|---|---|
| The PBIT does not open | Confirm that you downloaded the actual template and that your Desktop version supports the report. |
| `DataSource.NotFound` or file-not-found error | Check the absolute `pDataFolder` value and that all nine CSVs sit directly inside that folder. |
| Header, encoding or conversion errors | Check that the files are original CSVs with the expected headers. Compare the import settings with the saved M definitions rather than changing types indiscriminately. |
| Unexpected row counts or sales values | Check the source snapshot, refresh status and filter context. Rerun V01 and V02. |
| A monthly trend has blank periods | Check the full-month eligibility rule. A blank can be intentional, especially at the start or end of the observation window. |
| The geographic map does not render | Check connectivity, map availability and the local or organizational Power BI map settings. Use the ranking charts and saved screenshot for review if the map is unavailable. |
| A DAX validation file references an unknown measure | Make sure the query version corresponds to the saved model and check the measure names in the [measure documentation](dax-measures.md). |

## 10. Reproducibility boundaries

I use the documented snapshot as the reference for this project. Matching counts is useful, but it does not establish byte-for-byte identity or guarantee identical calculations for another dataset version. The model was validated in its development environment; I have not established a fresh-install test on a separate computer, or scheduled refresh in Power BI Service. I did record a local DAX Studio benchmark; use the [performance guide](performance-benchmark.md) to repeat the five workloads under comparable conditions.

If you change the data, transformations, model or DAX, treat the result as a new version and repeat the relevant checks. I would keep the original baseline and record what changed, why it changed and which tests were rerun.

For the interpretation of the results and their limitations, see [Business Insights](business-insights.md) and [Known Limitations](known-limitations.md).

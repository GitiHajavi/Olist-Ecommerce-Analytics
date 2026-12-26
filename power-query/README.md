# Power Query (M)

I kept the transformation logic in Power Query so that I could refresh the model from the original Olist CSVs without maintaining a separate set of processed files. The queries in this folder show exactly how the source tables are imported, typed, cleaned and enriched before they enter the semantic model.

The M expressions come from the saved project. I replaced only the machine-specific folder parameter with an example path for portability; the transformation expressions are unchanged.

## Query inventory

Each `.m` file contains one query expression. Use the filename without its extension as the query name in Power Query. The folder grouping below is for navigation in this repository, not an additional layer of transformations.

| Folder | Query | Purpose | Load to model |
|---|---|---|---|
| `parameters` | `pDataFolder` | Absolute path to the directory containing the nine original CSVs | No |
| `staging` | `Geolocation` | Standardize city names, remove duplicate observations, exclude invalid coordinates and average coordinates by postal prefix | No |
| `staging` | `AdditionalCategoryTranslations` | Three supplementary category mappings, including `unknown` | No |
| `staging` | `CategoryTranslation` | Combine the original and supplementary translation mappings | No |
| `staging` | `Transform File` | Retained CSV helper function; not referenced by the seven loaded queries | No |
| `dimensions` | `DimCustomers` | Customer records with representative postal coordinates | Yes |
| `dimensions` | `DimProducts` | Product attributes with English category names and invalid zero weights replaced by null | Yes |
| `dimensions` | `DimSellers` | Seller records with representative postal coordinates | Yes |
| `facts` | `FactOrders` | Order-level records, original timestamps and five date-only keys | Yes |
| `facts` | `FactOrderItems` | Item-level merchandise and freight amounts | Yes |
| `facts` | `FactPayments` | Payment-level values and installment information | Yes |
| `facts` | `FactReviews` | Review-level scores, comments and timestamps | Yes |

`DimDate` is a DAX calculated table, not a Power Query query. Its definition is in [dax/dim-date.dax](../dax/dim-date.dax).

## How to use these files

If you are opening the Power BI project, the queries are already included in the model. Follow the [setup guide](../docs/setup-guide.md) to configure the source folder and refresh. Do not paste the same queries into an existing model again.

To reconstruct the Power Query layer in a blank Power BI Desktop file:

1. Download the nine original CSV files (see the [dataset inventory](../docs/dataset.md)) and put them together in a local directory. Keep their original filenames and contents.
2. Create a required Text parameter called `pDataFolder`, or create a blank query with that name and paste the expression from `parameters/pDataFolder.m` into Advanced Editor. Set its value to the actual absolute directory path. The sample is `C:\Data\Olist\raw`; no trailing backslash is necessary.
3. Create the supporting queries `Geolocation` and `AdditionalCategoryTranslations`, followed by `CategoryTranslation`. Paste each corresponding file into Advanced Editor and use the exact query names. Disable Enable Load for the supporting tables. The unused `Transform File` function is retained for completeness and is not needed to rebuild the loaded tables.
4. Create the three dimension queries and four fact queries using the same procedure. Enable Load for these seven queries.
5. Choose Close & Apply. Review the import results against the baseline below. Reconstructing the full semantic model also requires the calendar, relationships, measures and model metadata described in [Semantic Model](../docs/semantic-model.md) and [DAX Measures](../docs/dax-measures.md).

## Preparation decisions

I kept postal prefixes and identifiers as text to preserve their source representation. Monetary values are typed as fixed decimal currency. I also kept the original order timestamps and added date-only keys instead of overwriting the timestamps, since the duration calculations need their original precision.

The lookup tables are prepared before enrichment. Geolocation is aggregated to one row per postal prefix, and the category lookup includes the missing mappings. The left joins preserve the customer, seller and product populations, even when coordinates are unavailable. I did not remove orders, payment records or reviews simply because they contain unusual or missing values. Where a KPI requires a valid interval or a particular order status, that rule belongs in the DAX calculation.

The review file uses UTF-8 with CSV quoting to accommodate quoted and multiline comments. Geolocation, sellers and category translations also use UTF-8; the remaining imports use Windows-1252, as in the saved model. These settings are retained rather than silently changed in the source export.

## Refresh checks

These are the reference row counts from the project's model validation. I use them as a first check that the source population has not been changed during preparation.

| Loaded query | Expected rows |
|---|---:|
| `DimCustomers` | 99,441 |
| `DimProducts` | 32,951 |
| `DimSellers` | 3,095 |
| `FactOrders` | 99,441 |
| `FactOrderItems` | 112,650 |
| `FactPayments` | 103,886 |
| `FactReviews` | 99,224 |

The geolocation lookup contains 19,011 postal prefixes after cleaning and aggregation. The completed category lookup contains 74 mappings. Matching row counts alone does not establish that every transformation is correct; I also check key uniqueness, lookup coverage and the financial and logistics measures. See [Data Cleaning](../docs/data-cleaning.md) and [Validation](../docs/validation.md) for the details.

The exported expressions contain no embedded transactional records. The small supplementary category mapping is part of the transformation logic. This source export has been checked against the saved query definitions, but rebuilding the queries from these individual files in a separate Power BI installation has not been tested.

Source data: [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce). See [DATA-LICENSE.md](../DATA-LICENSE.md) for the dataset's license and attribution requirements.

# Data Cleaning & Power Query

[Back to project overview](../README.md) · [Dataset](dataset.md) · [Data dictionary](data-dictionary.md)

## 1. How I approached data preparation

I did not want the cleaning process to change the business population just to make a KPI look better. I kept orders with missing child records and unusual payments; for duration calculations, I excluded invalid intervals rather than deleting the orders themselves.

I used Power Query for repeatable changes to the source representation and DAX for rules specific to a business measure. For example, an invalid product weight can be represented as null at refresh, but an order without a delivery timestamp should still count toward total orders.

The rules below follow the saved M definitions. Selected counts and enrichment steps were also checked against the raw CSVs in Python; the model counts come from recorded Power BI validation runs. A Python reproduction is not the same as a fresh Power Query execution.

## 2. Import and transformation architecture

I use a required text parameter, `pDataFolder`, to point to the local `data/raw/` folder. To refresh the report on another machine, change that parameter in Power Query before applying changes.

The model uses seven imported business tables and three supporting transformation queries: `Geolocation`, `CategoryTranslation`, and `AdditionalCategoryTranslations`. The latter queries are used for enrichment and are not loaded as separate semantic model tables. A `Transform File` helper exists in the saved query definitions, but the seven imported business tables read their CSV files directly; it is not part of their active source dependency chain.

```mermaid
flowchart TD
    P[pDataFolder] --> O[FactOrders]
    P --> I[FactOrderItems]
    P --> PA[FactPayments]
    P --> R[FactReviews]
    P --> C[DimCustomers]
    P --> S[DimSellers]
    P --> PR[DimProducts]
    P --> G[Geolocation]
    P --> T[CategoryTranslation]
    A[AdditionalCategoryTranslations] --> T
    G --> C
    G --> S
    T --> PR
    O --> D[DimDate: DAX calculated table]
```

### CSV parsing settings

All source files use a comma delimiter, a fixed expected column count and promoted headers. The following settings reflect the saved M code, rather than a proposed uniform encoding policy.

| Source / query | Columns | Encoding | QuoteStyle |
|---|---:|---|---|
| Orders | 8 | Windows-1252 (1252) | None |
| Order items | 7 | Windows-1252 (1252) | None |
| Payments | 5 | Windows-1252 (1252) | None |
| Customers | 5 | Windows-1252 (1252) | None |
| Products | 9 | Windows-1252 (1252) | None |
| Reviews | 7 | UTF-8 (65001) | Csv |
| Sellers | 4 | UTF-8 (65001) | None |
| Geolocation | 5 | UTF-8 (65001) | None |
| Category translation | 2 | UTF-8 (65001) | None |

I kept `QuoteStyle.Csv` for reviews because comments may contain quoted line breaks. The five sources configured as Windows-1252 contain only ASCII bytes in the available files, so those settings do not change their text here. If the source files are replaced, check the encoding again before refresh.

### Type assignment

| Field group | Power Query type | Rationale |
|---|---|---|
| Identifiers, postal-code prefixes, categories and status fields | `type text` | Preserve identifiers and leading zeros; avoid numeric aggregation of keys. |
| Operational and review timestamps | `type datetime` | Preserve time-of-day information for duration calculations. |
| Order date aliases | `type date` | Support date-level relationships without time components. |
| Item sequence, payment sequence, installments, ratings and product measurements | `Int64.Type` | Store discrete counts and source integer measurements. |
| Item price, freight and payment value | `Currency.Type` | Fixed-decimal monetary representation. |
| Latitude and longitude | `type number` / `type nullable number` | Preserve fractional coordinates and unmatched locations. |

The transformations do not perform a currency conversion. All financial amounts remain in BRL.

## 3. Transactional fact tables

| Table | Applied M transformations | Raw rows | Model baseline rows |
|---|---|---:|---:|
| `FactOrders` | Import, promote headers, assign types, add five date aliases | 99,441 | 99,441 |
| `FactOrderItems` | Import, promote headers, assign types | 112,650 | 112,650 |
| `FactPayments` | Import, promote headers, assign types | 103,886 | 103,886 |
| `FactReviews` | Import, promote headers, assign types | 99,224 | 99,224 |

### Orders and date preparation

I kept the original timestamps for elapsed-time calculations and created five date-only aliases with `Date.From` for relationships to the calendar:

| Original timestamp | Date alias |
|---|---|
| `order_purchase_timestamp` | `PurchaseDate` |
| `order_approved_at` | `ApprovalDate` |
| `order_delivered_carrier_date` | `CarrierDate` |
| `order_delivered_customer_date` | `DeliveryDate` |
| `order_estimated_delivery_date` | `EstimatedDeliveryDate` |

Missing timestamps are not imputed. The aliases support the dedicated date dimension; the original timestamps remain available for logistics measures. `DimDate` is generated in DAX rather than Power Query, covering full calendar years across the five order date roles (2016–2018; 1,096 dates).

### Order items and payments

I kept items and payments in separate facts, with their respective composite keys. Joining them directly on `order_id` could multiply both amounts when an order has more than one item and payment.

I kept all nine zero-value payment records (six `voucher`, three `not_defined`) and the two credit-card records with zero installments. There were no negative payment values in the raw files. A zero-value payment is not the same as an order with no payment record, and the source alone does not justify reclassifying it.

### Reviews

I kept missing review titles and messages as null. A numeric rating can be valid without a written comment. Since `review_id` is not unique on its own, I used the review–order combination as the logical key and retained all 99,224 records.

## 4. Geolocation preparation and enrichment

The geolocation file was the main exception to my row-preservation approach. It contains repeated observations for the same postal prefix. A direct merge would multiply customer and seller rows, so I first reduced the lookup to one representative coordinate pair per prefix.

The saved `Geolocation` query implements the following sequence:

1. Import the five source fields and assign their types.
2. Standardize city names with `Text.Lower(Text.Clean(Text.Trim(_)))`.
3. Remove exact duplicates across all standardized fields using `Table.Distinct`.
4. Exclude rows with missing coordinates or coordinates outside an approximate Brazilian bounding box.
5. Group by `geolocation_zip_code_prefix` and calculate the arithmetic mean of latitude and longitude using `List.Average`.

The coordinate filter is inclusive: latitude from -34 to 6 degrees and longitude from -74 to -28 degrees. It is a pragmatic range check, not a point-in-country or postal-code accuracy test.

### Transformation counts

The following counts were reproduced from the raw file using the saved rule sequence in Python.

| Stage | Rows | Change |
|---|---:|---:|
| Raw observations | 1,000,163 | — |
| After city normalization and exact deduplication | 738,332 | -261,831 |
| After coordinate validation | 738,305 | -27 |
| After grouping by postal-code prefix | 19,011 | One row per prefix |

The reduction in the last stage represents aggregation, not deletion of transactional records. Repeated observations that are not exact duplicates still contribute to the arithmetic mean. These coordinates are approximate references; they do not represent verified customer addresses, official state centroids or actual delivery routes.

### Customer and seller enrichment

Both dimension queries standardize their city names with the same trim, clean and lowercase pattern and use a `JoinKind.LeftOuter` merge on postal-code prefix. Latitude and longitude are then expanded under dimension-specific column names.

| Dimension | Input rows | Matched to cleaned lookup | Unmatched | Model baseline rows |
|---|---:|---:|---:|---:|
| `DimCustomers` | 99,441 | 99,162 (99.72%) | 279 | 99,441 |
| `DimSellers` | 3,095 | 3,088 (99.77%) | 7 | 3,095 |

Unmatched records retain null coordinates. No customer or seller is removed solely because a geographic match is unavailable. Raw lookup coverage is slightly different from cleaned lookup coverage: one additional customer record loses its match after coordinate validation. The unmatched counts refer to dimension records, not distinct people or affected order items.

## 5. Product preparation and category translation

The `DimProducts` query standardizes Portuguese category names using `Text.Trim(Text.Clean(Text.Lower(_)))`. Missing or empty categories are replaced with `unknown`. Other missing product attributes are retained as null rather than estimated.

### Product metadata decisions

| Observation | Treatment |
|---|---|
| 610 products without category, name length, description length and photo count | Retain products; assign `unknown` category; leave other missing attributes null. |
| Two products with missing weight | Preserve nulls. |
| Four products with zero weight | Replace zero with null in `product_weight_g` using `Table.ReplaceValue`. |
| Source spelling `product_name_lenght` and `product_description_lenght` | Preserve field names to maintain traceability and compatibility. |

The weight rule results in six null weights in the reproduced transformation. It does not estimate physical weight or change order quantities. The saved M query also contains a final identity rename for the two `lenght` fields; it does not change their names or values.

### Completing the category lookup

The original category translation file contains 71 mappings. After standardizing its Portuguese and English labels, the `CategoryTranslation` query appends three explicit mappings from `AdditionalCategoryTranslations`:

| Portuguese source category | Added English label | Affected product records |
|---|---|---:|
| `pc_gamer` | `gaming_pc` | 3 |
| `portateis_cozinha_e_preparadores_de_alimentos` | `small_kitchen_appliances_and_food_processors` | 10 |
| `unknown` | `unknown` | 610 |

The resulting lookup contains 74 distinct category keys. The 623 initially unmatched product records are covered by the three additional mappings. A left merge followed by expansion adds `product_category_name_english` without altering the product grain.

| Coverage check | Result |
|---|---:|
| Original product rows | 32,951 |
| Matched against original category lookup | 32,328 |
| Matched after category completion | 32,951 |
| Unmatched after category completion | 0 |
| Model baseline product rows | 32,951 |

The added translations are project-defined labels, not translations supplied by the original dataset publisher.

## 6. Exceptions retained for analytical treatment

I did not handle every exception at refresh. The following cases affect particular analyses and are better made visible in the report or handled within the relevant measure.

| Finding | Treatment |
|---|---|
| 775 orders without items, 1 without payments, 768 without reviews | Retain parent orders and report completeness exceptions. |
| R$ 165,318.88 net payment discrepancy | Retain recorded amounts; reconcile sales, freight and payments at order level rather than forcing equality. |
| Duplicate standalone review identifiers | Preserve distinct review–order combinations. |
| Missing operational timestamps | Retain rows; require the timestamps needed by each duration calculation. |
| Negative logistics durations | Exclude invalid timestamp pairs from the relevant DAX duration measures. |
| Delivered orders without a delivery timestamp | Retain delivered status and sales; exclude from delivery duration calculations. |
| Sparse first and last months | Apply a separate DAX eligibility rule to detailed sales trend analysis; retain all source rows. |

### Logistics duration exclusions

The raw timestamp check below counts rows having both timestamps required for each duration. Negative durations are identified by the end timestamp preceding the start timestamp. These counts are diagnostics, not counts of records deleted during refresh.

| Duration | Available timestamp pairs | Negative pairs | Valid nonnegative pairs |
|---|---:|---:|---:|
| Approval: purchase to approval | 99,281 | 0 | 99,281 |
| Dispatch: purchase to carrier | 97,658 | 166 | 97,492 |
| Processing: approval to carrier | 97,644 | 1,359 | 96,285 |
| Shipping: carrier to delivery | 96,475 | 23 | 96,452 |
| Delivery: purchase to delivery | 96,476 | 0 | 96,476 |

For delivery duration, a further status rule restricts the measure to delivered orders. Eight of the 96,478 delivered orders lack a delivery timestamp; six non-delivered orders have one. The final valid delivery-duration sample is therefore 96,470. The exclusions affect the duration measures, not the underlying order count. Anomalies can overlap across duration definitions; the negative-pair counts should not be summed as a count of distinct affected orders.

The detailed Sales & Revenue trend measures similarly require at least one recorded order item on every calendar day of a month, and full inclusion of that month in the selected date context. This is an analytical coverage proxy, not a source completeness guarantee. It does not remove dates or transactions from the imported tables.

## 7. Preservation checks and reproducibility

| Imported table | Raw rows | Validated model rows | Difference |
|---|---:|---:|---:|
| FactOrders | 99,441 | 99,441 | 0 |
| FactOrderItems | 112,650 | 112,650 | 0 |
| FactPayments | 103,886 | 103,886 | 0 |
| FactReviews | 99,224 | 99,224 | 0 |
| DimCustomers | 99,441 | 99,441 | 0 |
| DimProducts | 32,951 | 32,951 | 0 |
| DimSellers | 3,095 | 3,095 | 0 |

I compared the raw counts with the V01 model baseline and checked selected enrichment outcomes in Python. The financial, duration, integrity, calendar and relationship queries provide further checks (see [Validation](validation.md)). Matching row counts does not prove every field value is unchanged.

To reproduce the preparation, obtain the nine original CSV files, place them in `data/raw/`, update `pDataFolder`, and refresh the model. The saved M definitions are the authoritative transformation implementation. The `power-query/` directory is intended to hold the corresponding exported source definitions; this document describes them rather than introducing a separate transformation pipeline.

The result is a model that preserves the original transactional population while making the known exceptions visible. The next step is to understand how those records relate in the [semantic model](semantic-model.md).

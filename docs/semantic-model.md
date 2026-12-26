# Semantic Model & Relationships

[Back to project overview](../README.md) · [Dataset](dataset.md) · [Data dictionary](data-dictionary.md) · [Data cleaning](data-cleaning.md)

## 1. Why I chose this model

The central business event is an order, but an order is not the same as an item, a payment or a review. I kept those facts at their own grain so that I could analyze sales, payment records and delivery performance without inflating totals through joins.

I built an order-centered, multi-fact dimensional model: four business dimensions, four fact tables and seven disconnected tables for organizing measures. `FactOrders` acts as the hub for its three child facts. This is not a conventional single-fact star schema.

The inventory follows the saved TMDL definitions and recorded Power BI checks. The logical keys and order timestamps were also checked against the source CSVs in Python. The final visual refinements did not require changes to this structure.

## 2. Model inventory

| Component | Count / configuration |
|---|---:|
| Storage mode | Import |
| Imported business tables (Power Query) | 7 |
| Calculated date dimension (DAX) | 1 |
| Calculated measure-hosting tables | 7 |
| Total model tables | 15 |
| Explicit model columns | 80 |
| DAX measures | 91 |
| Relationships | 11 |
| Active relationships | 7 |
| Inactive relationships | 4 |
| Relationship cardinality | Many-to-one (11/11) |
| Cross-filter direction | Single (11/11) |
| Model culture | en-US |
| Compatibility level | 1606 |
| Automatic date/time | Disabled |

The business table counts match the corresponding seven raw business CSVs. `DimDate` and the measure-hosting tables are generated in the model rather than imported.

| Table | Rows | Grain | Logical key |
|---|---:|---|---|
| `DimCustomers` | 99,441 | One order-associated customer record | `customer_id` |
| `DimDate` | 1,096 | One calendar day | `Date` |
| `DimProducts` | 32,951 | One product | `product_id` |
| `DimSellers` | 3,095 | One seller | `seller_id` |
| `FactOrders` | 99,441 | One order | `order_id` |
| `FactOrderItems` | 112,650 | One item position within an order | `order_id` + `order_item_id` |
| `FactPayments` | 103,886 | One payment record within an order | `order_id` + `payment_sequential` |
| `FactReviews` | 99,224 | One review–order record | `review_id` + `order_id` |
| M01–M07 | 1 each | Technical placeholder, not a business event | None |

A logical key describes the uniqueness expected and tested at the table grain. Composite keys are used for validation; they are not composite Power BI relationships. The three child fact tables relate to `FactOrders` through their single `order_id` column.

## 3. Relationship architecture

Read the arrows below as the direction in which a filter can travel, from the one side to the many side. Solid arrows are active paths; dashed arrows represent the four alternative dates, which a measure must activate explicitly.

```mermaid
flowchart TD
    D[DimDate] -->|PurchaseDate| O[FactOrders]
    D -. ApprovalDate .-> O
    D -. CarrierDate .-> O
    D -. DeliveryDate .-> O
    D -. EstimatedDeliveryDate .-> O
    C[DimCustomers] -->|customer_id| O
    O -->|order_id| I[FactOrderItems]
    O -->|order_id| P[FactPayments]
    O -->|order_id| R[FactReviews]
    PR[DimProducts] -->|product_id| I
    S[DimSellers] -->|seller_id| I
```

`Geolocation`, `CategoryTranslation` and `AdditionalCategoryTranslations` support enrichment in Power Query and do not appear as independent model tables. The seven measure-hosting tables are omitted from the diagram because they have no relationships.

### Complete relationship inventory

The table below uses the actual many-side and one-side endpoint names in the saved relationship definitions. All 11 relationships are configured as many-to-one with single-direction filtering from the one side to the many side, as confirmed in the previously executed V21 metadata checks.

| ID | Many-side column | One-side column | Active |
|---|---|---|---|
| R01 | `FactOrders[customer_id]` | `DimCustomers[customer_id]` | Yes |
| R02 | `FactOrders[PurchaseDate]` | `DimDate[Date]` | Yes |
| R03 | `FactOrders[ApprovalDate]` | `DimDate[Date]` | No |
| R04 | `FactOrders[CarrierDate]` | `DimDate[Date]` | No |
| R05 | `FactOrders[DeliveryDate]` | `DimDate[Date]` | No |
| R06 | `FactOrders[EstimatedDeliveryDate]` | `DimDate[Date]` | No |
| R07 | `FactOrderItems[order_id]` | `FactOrders[order_id]` | Yes |
| R08 | `FactPayments[order_id]` | `FactOrders[order_id]` | Yes |
| R09 | `FactReviews[order_id]` | `FactOrders[order_id]` | Yes |
| R10 | `FactOrderItems[product_id]` | `DimProducts[product_id]` | Yes |
| R11 | `FactOrderItems[seller_id]` | `DimSellers[seller_id]` | Yes |

The R01–R11 labels are just row identifiers for this reference table; they are not Power BI relationship GUIDs.

I configured the customer relationship as many-to-one even though both tables have 99,441 rows in this dataset. Filter behavior follows the configured relationship, not the observed equality of row counts. I did not use `customer_unique_id` as a relationship key because a customer can have multiple order-associated records.

## 4. Grain preservation and customer identity

### Separate transactional facts

An order can contain several items, multiple payment records and review records. Joining these child tables to each other at order level without first aggregating to a common grain can multiply records. For example, an order with two items and three payments would produce six item–payment combinations if the two child tables were directly joined on `order_id`.

With separate facts, I can calculate each KPI at its natural grain:

- Merchandise sales and freight are calculated from `FactOrderItems`.
- Order counts and delivery lifecycle metrics are based on `FactOrders`.
- Payment totals are calculated from `FactPayments`.
- Review counts and review scores are based on `FactReviews`.

Cross-fact calculations, such as financial reconciliation and delivery-versus-satisfaction analysis, require a defined order context. The shared order key provides that context without flattening the transaction tables or assuming that each order has exactly one child record of every type.

### Customer identifiers

The two customer identifiers answer different questions:

| Field | Role |
|---|---|
| `customer_id` | Unique identifier of an order-associated customer record; relationship key |
| `customer_unique_id` | Persistent customer identity across orders; customer behavior analysis |

The raw customer data contains 99,441 unique `customer_id` records and 96,096 distinct `customer_unique_id` values. Counting customer records as distinct people would therefore overstate the customer base. The saved customer measure uses the order context and groups by persistent customer identity:

```dax
TotalCustomers =
COUNTROWS(
    SUMMARIZE(
        FactOrders,
        DimCustomers[customer_unique_id]
    )
)
```

This distinction is also important for repeat-customer metrics. The customer identifier alone does not establish lifetime retention outside the available observation period.

## 5. Date dimension and multiple event dates

The model uses a single dedicated calculated date table instead of automatic date hierarchies. `DimDate` is generated from the minimum and maximum dates across all five order lifecycle date aliases, extending the boundaries to the first and last day of their respective calendar years. The validated range is January 1, 2016 through December 31, 2018, inclusive (1,096 days).

The source event timestamps are preserved for calculations that require elapsed time. Five date-only aliases are created in Power Query with `Date.From` so that calendar relationships do not depend on the time component of the original timestamps.

| Original timestamp | Date alias | Date relationship | Missing timestamps in raw data |
|---|---|---|---:|
| `order_purchase_timestamp` | `PurchaseDate` | Active | 0 |
| `order_approved_at` | `ApprovalDate` | Inactive | 160 |
| `order_delivered_carrier_date` | `CarrierDate` | Inactive | 1,783 |
| `order_delivered_customer_date` | `DeliveryDate` | Inactive | 2,965 |
| `order_estimated_delivery_date` | `EstimatedDeliveryDate` | Inactive | 0 |

Purchase date is the default reporting date. Approval, carrier handover, customer delivery and estimated delivery are alternative event contexts, not equivalent descriptions of the same business date.

The alternative date measures activate the required relationship within `CALCULATE`. For example, the saved delivery-date measure is:

```dax
OrdersByDeliveryDate =
CALCULATE(
    [TotalOrders],
    USERELATIONSHIP(
        DimDate[Date],
        FactOrders[DeliveryDate]
    ),
    KEEPFILTERS(
        NOT ISBLANK(FactOrders[DeliveryDate])
    )
)
```

`OrdersByApprovalDate` and `OrdersByCarrierDate` use the equivalent logic for their respective aliases. `OrdersByEstimatedDeliveryDate` activates its relationship without an explicit blank-date exclusion; the current source has no missing estimated delivery dates.

An event-date count is not necessarily a status count. In the full dataset, `OrdersByDeliveryDate` counts 96,476 orders with delivery timestamps, whereas `DeliveredOrders` counts 96,478 orders with delivered status. Eight delivered orders lack a delivery timestamp and six non-delivered orders contain one. The delivery-duration population is separately restricted to eligible delivered orders (96,470 records). These figures are deliberately not forced to match.

### Calendar attributes and trend eligibility

The calendar includes year, quarter, month, weekday, ISO week and ISO week-numbering year, a weekend flag, and a Year → Quarter → Month → Date hierarchy. Five explicit sort mappings support chronological display:

| Display column | Sort column |
|---|---|
| `MonthName` | `MonthNumber` |
| `QuarterName` | `QuarterNumber` |
| `YearMonth` | `YearMonthSort` |
| `YearMonthShort` | `YearMonthSort` |
| `ISOYearWeek` | `ISOYearWeekSort` |

`YearMonthShort` uses an abbreviated English label (`MMM yy`) for compact report axes.

The hidden calculated column `IsSalesTrendEligibleMonth` is a refresh-time indicator: a calendar month qualifies if every day contains at least one recorded order item based on purchase date. It is independent of report slicers. The measure `IsFullSalesTrendMonth` adds a run-time requirement that the full calendar month be present in the current date selection. The dedicated trend measures use these controls; the underlying date dimension and ordinary sales measures retain the full dataset.

The 18 eligible months and six comparable year-over-year months are an analytical coverage rule, not proof of complete transaction capture. See the data cleaning and validation documentation for the exception analysis and tests.

## 6. Filter propagation and analytical boundaries

I chose single-direction relationships to make filter propagation predictable. I would rather prevent an invalid interaction than enable bidirectional filtering just to make every chart respond.

| Source filter | Tables reached through active relationships (in addition to source) |
|---|---|
| `DimDate` | `FactOrders`, `FactOrderItems`, `FactPayments`, `FactReviews` (purchase-date context) |
| `DimCustomers` | `FactOrders`, `FactOrderItems`, `FactPayments`, `FactReviews` |
| `FactOrders` | `FactOrderItems`, `FactPayments`, `FactReviews` |
| `DimProducts` | `FactOrderItems` |
| `DimSellers` | `FactOrderItems` |
| `FactOrderItems` | None |
| `FactPayments` | None |
| `FactReviews` | None |

This table describes ordinary relationship propagation, not every possible DAX evaluation. Individual measures can modify filter context explicitly, and the report can suppress or highlight an interaction. For example, a customer-state filter reaches the order and child fact tables but does not reverse-filter the product or seller dimensions. Product-level measures based on item rows still respond to the filtered item population.

### Example: product category and average order value

The saved model defines merchandise sales and average order value as follows:

```dax
TotalSales = SUM(FactOrderItems[price])

AverageOrderValue = DIVIDE([TotalSales], [TotalOrders])
```

A product-category filter changes the numerator through `FactOrderItems` but does not, by itself, filter `FactOrders`. Interpreting the resulting ratio as the average value of orders containing that category would be misleading. A category-specific order-value measure would require an explicitly defined denominator and consideration of orders containing multiple categories.

The same principle applies to other child-fact selections. A payment-method filter does not automatically identify merchandise sales attributable to that method; an order can use more than one payment method. A review-score filter does not automatically redefine the order population. Appropriate report interactions are therefore controlled rather than assumed to work in both directions.

These constraints are intentional. They protect the meaning of business metrics and prevent implicit changes to the population being analyzed. Detailed visual interaction settings belong in the separate visual interaction documentation.

## 7. Measure organization and model usability

I organized the measures by subject area in seven disconnected tables. Each has one hidden placeholder column; none represents a business entity or participates in a relationship.

| Measure table | Measures |
|---|---:|
| `M01 - Sales & Revenue` | 18 |
| `M02 - Order Performance` | 12 |
| `M03 - Logistics & Delivery` | 18 |
| `M04 - Customer Behavior` | 8 |
| `M05 - Customer Satisfaction` | 10 |
| `M06 - Time Intelligence` | 19 |
| `M07 - KPI Validation` | 6 |
| **Total** | **91** |

All 91 measures have descriptions and display folders in the saved model. Seven technical measures are hidden: the six M07 validation measures and the M01 helper `IsFullSalesTrendMonth`. The other 84 measures remain visible.

Of the 80 explicit columns, 62 are visible and 18 are hidden. Hidden columns include the seven placeholders, three date support fields, five event-date aliases and three relationship keys. The 73 business and analytical columns are configured as Don't summarize, promoting the use of explicit measures rather than implicit sums.

I hide technical fields to keep the field list usable, not to restrict data access. Hidden fields remain available to relationships, calculations and existing visuals. I kept original source names where appropriate, including their spelling inconsistencies, so the fields are traceable back to the CSVs. See the [data dictionary](data-dictionary.md).

## 8. Relationship and model validation

I validated the relationship structure separately from the reported KPI values. Correct totals alone are not sufficient evidence that the model will behave correctly under different filter contexts.

### Previously executed Power BI checks

| Suite | Scope | Recorded result |
|---|---|---|
| V01 | Baseline row counts for the eight business tables | 8/8 matched |
| V06 | Calendar continuity, date boundaries, time intelligence and alternative event dates | 32 PASS, 5 INFO, 0 FAIL |
| V19 | Measure metadata and visibility; AOV measure rename regression | Both composite assertions PASS |
| V20 | Column inventory, visibility, descriptions, summarization and sort mappings | Four composite assertions PASS; inventory reviewed separately |
| V21 | Relationship configuration and nonblank foreign-key integrity | Configuration PASS; 11/11 integrity checks PASS |

V21 compares the actual relationship endpoints and active flags with an explicit expected inventory. Its configuration assertion also checks cardinality, cross-filter behavior, relationship state, security filtering behavior and the `RelyOnReferentialIntegrity` flag. All 11 relationships were reported as Ready, with Single security filtering and `RelyOnReferentialIntegrity` set to false.

The integrity tests use set differences between distinct foreign-key and referenced-key values. All 11 returned zero unmatched nonblank keys. Blank event dates are deliberately excluded from orphan-key detection and are assessed separately as data-quality findings. Zero unmatched keys does not establish that every parent order has a corresponding item, payment or review record.

### Source-level checks

The raw CSV checks found no missing key components or duplicate logical keys across the seven imported business tables. Six identifier-based foreign-key mappings were also checked:

| Source key | Referenced key | Unmatched distinct nonblank keys |
|---|---|---:|
| Orders — `customer_id` | Customers — `customer_id` | 0 |
| Order items — `order_id` | Orders — `order_id` | 0 |
| Payments — `order_id` | Orders — `order_id` | 0 |
| Reviews — `order_id` | Orders — `order_id` | 0 |
| Order items — `product_id` | Products — `product_id` | 0 |
| Order items — `seller_id` | Sellers — `seller_id` | 0 |

All five original order timestamp fields were also parsed, and their nonblank values fall within the calendar-year boundaries of 2016–2018. This independently supports the calendar range and the missing-date counts in Section 5. It is not a fresh execution of the DAX date table or relationship engine.

Missing child records, financial discrepancies and invalid logistics durations remain separate analytical findings. They are not resolved by the presence of valid relationship keys.

## 9. Design boundaries and future extensions

The model supports the analytical requirements of the eight report pages without introducing many-to-many or bidirectional relationships. A future requirement for order-level metrics by product, seller, payment method or review score should be addressed through explicitly defined measures or a separately validated model extension, not by reversing relationships without assessing their consequences.

Postal-code coordinates are approximate locations; derived geographic metrics must not be interpreted as actual transportation routes. The model also does not establish Olist's recognized revenue, profit or cost structure merely because merchandise sales, freight and payments can be reconciled.

For future changes to grain, relationships, active dates or measure definitions, I would rerun the relevant numerical and interaction checks before publishing a new version. See [Validation](validation.md).

# Semantic Model Data Dictionary

[Back to project overview](../README.md) · [Dataset documentation](dataset.md)

## 1. How to read this dictionary

I use this dictionary as a reference when building or modifying measures. It is especially useful when two similar fields have different meanings, such as a customer record versus a distinct customer, or a timestamp versus its date-only alias.

It covers all 80 explicitly defined columns in the 15 model tables. Measures are documented in the [DAX catalog](dax-measures.md); engine-generated row-number columns and non-loaded Power Query lookups are outside this inventory. Definitions follow the stored TMDL metadata, with additional notes on logical keys and usage. Counts are from the validated model baseline.

| Inventory | Count |
|---|---:|
| Business tables (4 dimensions and 4 facts) | 8 |
| Measure-hosting tables | 7 |
| Explicit columns | 80 |
| Business and analytical columns | 73 |
| Visible columns | 62 |
| Hidden columns | 18 |
| Columns with descriptions | 80 |
| Explicit sort-by mappings | 5 |

**Reading the dictionary:** `Visible` and `Hidden` refer to the report field list, not data access permissions. All 73 business and analytical columns have default summarization set to **None (Don’t summarize)**. The seven hidden placeholders have default summarization **Sum** but are not used for business analysis. Explicit DAX measures are preferred for aggregations.

Data types are expressed in familiar Power BI terminology. Date-only fields are distinguished from timestamps. Where TMDL omits an explicit type for calculated columns or placeholders, the type is identified from the expression and the previously validated column metadata. Key labels describe logical uniqueness and relationship roles, not a claim that every key has a physical database constraint.

## 2. Table inventory

| Table | Baseline rows | Columns | Grain | Logical key |
|---|---:|---:|---|---|
| `DimCustomers` | 99,441 | 7 | One order-associated customer record. | `customer_id` |
| `DimDate` | 1,096 | 18 | One calendar day. | `Date` |
| `DimProducts` | 32,951 | 10 | One product. | `product_id` |
| `DimSellers` | 3,095 | 6 | One seller. | `seller_id` |
| `FactOrders` | 99,441 | 13 | One order. | `order_id` |
| `FactOrderItems` | 112,650 | 7 | One item position in an order. | `order_id` + `order_item_id` |
| `FactPayments` | 103,886 | 5 | One payment record in an order. | `order_id` + `payment_sequential` |
| `FactReviews` | 99,224 | 7 | One review–order record. | `review_id` + `order_id` |
| Seven measure-hosting tables | 1 each (calculated placeholder) | 7 total | Technical only | None |

## 3. Dimensions

### DimCustomers

**Source:** `olist_customers_dataset.csv` + geolocation lookup  
**Grain:** One order-associated customer record.  
**Logical key:** `customer_id`

| Column | Data type | Visibility | Definition / usage |
|---|---|---|---|
| `customer_id` | Text | Visible | Unique identifier for the customer record associated with an order. Used to relate customer records to the orders table. **Key; relationship one-side.** |
| `customer_unique_id` | Text | Visible | Persistent customer identifier used to identify the same customer across multiple orders. **Customer identity.** |
| `customer_zip_code_prefix` | Text | Visible | Five-digit postal code prefix of the customer location. |
| `customer_city` | Text | Visible | Recorded city of the customer location. **Data category: City.** |
| `customer_state` | Text | Visible | Recorded Brazilian state code of the customer location. **Data category: StateOrProvince.** |
| `customer_latitude` | Decimal number | Visible | Latitude in decimal degrees derived from postal-prefix geolocation of the customer location. **Data category: Latitude.** |
| `customer_longitude` | Decimal number | Visible | Longitude in decimal degrees derived from postal-prefix geolocation of the customer location. **Data category: Longitude.** |

`customer_id` is the relationship key; `customer_unique_id` is the repeatable customer identity used for distinct-customer metrics. Coordinates are postal-prefix averages from a left join, not exact addresses. Missing coordinates remain blank.

### DimDate

**Source:** DAX calculated table and calculated columns  
**Grain:** One calendar day.  
**Logical key:** `Date`

| Column | Data type | Visibility | Definition / usage |
|---|---|---|---|
| `Date` | Date | Visible | Unique calendar date in the date dimension. **Key; relationship one-side.** |
| `Year` | Whole number | Visible | Calendar year of the date. |
| `MonthNumber` | Whole number | Visible | Calendar month number from 1 to 12. |
| `MonthName` | Text | Visible | Full calendar month name. **Sort by `MonthNumber`.** |
| `QuarterNumber` | Whole number | Visible | Calendar quarter number from 1 to 4. |
| `QuarterName` | Text | Visible | Calendar quarter label from Q1 to Q4. **Sort by `QuarterNumber`.** |
| `YearMonthSort` | Whole number | Hidden | Numeric chronological month sort key in YYYYMM format. **Sort key.** |
| `YearMonth` | Text | Visible | Calendar year and month label in YYYY-MM format. **Sort by `YearMonthSort`.** |
| `DayOfMonth` | Whole number | Visible | Day number within the calendar month. |
| `DayOfWeekNumber` | Whole number | Visible | Weekday number from 1 (Monday) to 7 (Sunday). |
| `DayOfWeekName` | Text | Visible | Full weekday name. |
| `WeekNumber` | Whole number | Visible | ISO week number of the date. |
| `ISOYear` | Whole number | Visible | ISO week-numbering year of the date. |
| `ISOYearWeekSort` | Whole number | Hidden | Numeric chronological ISO week sort key combining ISO year and week number. **Sort key.** |
| `ISOYearWeek` | Text | Visible | ISO week and ISO year display label. **Sort by `ISOYearWeekSort`.** |
| `IsWeekend` | True/False | Visible | Indicates whether the date falls on Saturday or Sunday. |
| `IsSalesTrendEligibleMonth` | True/False | Hidden | Identifies calendar months with at least one recorded order item on every calendar day, based on purchase date. Used to determine eligibility for monthly sales trend, average order value, and year-over-year growth analysis. Evaluated at data refresh and independent of report slicers. **Eligibility flag.** |
| `YearMonthShort` | Text | Visible | Displays the calendar year and month in an abbreviated English format (MMM yy) for improved readability on time-series visual axes. **Sort by `YearMonthSort`.** |

The calendar spans 2016-01-01 to 2018-12-31 in the validated snapshot (1,096 days). Its bounds are calculated from the earliest and latest years across the five order date roles. The Calendar Hierarchy uses Year → QuarterName → MonthName → Date. The eligibility flag is evaluated at refresh and does not by itself ensure that a report selection contains an entire month.

### DimProducts

**Source:** `olist_products_dataset.csv` + category translation lookup  
**Grain:** One product.  
**Logical key:** `product_id`

| Column | Data type | Visibility | Definition / usage |
|---|---|---|---|
| `product_id` | Text | Visible | Identifier of the product. **Key; relationship one-side.** |
| `product_category_name` | Text | Visible | Product category name in the source language. |
| `product_name_lenght` | Whole number | Visible | Recorded length of the product name in characters. |
| `product_description_lenght` | Whole number | Visible | Recorded length of the product description in characters. |
| `product_photos_qty` | Whole number | Visible | Recorded number of product photographs. |
| `product_weight_g` | Whole number | Visible | Recorded product weight in grams; zero weights are treated as missing. |
| `product_length_cm` | Whole number | Visible | Recorded product length in centimeters. |
| `product_height_cm` | Whole number | Visible | Recorded product height in centimeters. |
| `product_width_cm` | Whole number | Visible | Recorded product width in centimeters. |
| `product_category_name_english` | Text | Visible | English product category label from the category mapping. |

The source spellings `product_name_lenght` and `product_description_lenght` are deliberately retained for traceability. Missing categories are assigned `unknown`; the English category is populated through a left join to the translation lookup. Zero weights are replaced with null rather than treated as real weights.

### DimSellers

**Source:** `olist_sellers_dataset.csv` + geolocation lookup  
**Grain:** One seller.  
**Logical key:** `seller_id`

| Column | Data type | Visibility | Definition / usage |
|---|---|---|---|
| `seller_id` | Text | Visible | Identifier of the seller. **Key; relationship one-side.** |
| `seller_zip_code_prefix` | Text | Visible | Five-digit postal code prefix of the seller location. |
| `seller_city` | Text | Visible | Recorded city of the seller location. **Data category: City.** |
| `seller_state` | Text | Visible | Recorded Brazilian state code of the seller location. **Data category: StateOrProvince.** |
| `seller_latitude` | Decimal number | Visible | Latitude in decimal degrees derived from postal-prefix geolocation of the seller location. **Data category: Latitude.** |
| `seller_longitude` | Decimal number | Visible | Longitude in decimal degrees derived from postal-prefix geolocation of the seller location. **Data category: Longitude.** |

Coordinates are postal-prefix averages from the same geolocation lookup as DimCustomers. Postal prefixes are text identifiers, not numeric measurements.

## 4. Fact tables

### FactOrders

**Source:** `olist_orders_dataset.csv` + date-only aliases  
**Grain:** One order.  
**Logical key:** `order_id`

| Column | Data type | Visibility | Definition / usage |
|---|---|---|---|
| `order_id` | Text | Visible | Identifier of the order. **Key; relationship one-side.** |
| `customer_id` | Text | Hidden | Order-associated customer record identifier. **Foreign key → DimCustomers.** |
| `order_status` | Text | Visible | Recorded fulfillment status of the order. |
| `order_purchase_timestamp` | Date/time | Visible | Recorded date and time of order placement. |
| `order_approved_at` | Date/time | Visible | Recorded date and time of order approval. |
| `order_delivered_carrier_date` | Date/time | Visible | Recorded date and time of handover to the shipping carrier. |
| `order_delivered_customer_date` | Date/time | Visible | Recorded date and time of delivery to the customer. |
| `order_estimated_delivery_date` | Date/time | Visible | Recorded estimated delivery date and time. |
| `PurchaseDate` | Date | Hidden | Date-only value derived from the order purchase timestamp. **FK → DimDate (active).** |
| `ApprovalDate` | Date | Hidden | Date-only value derived from the order approval timestamp. **FK → DimDate (inactive).** |
| `CarrierDate` | Date | Hidden | Date-only value derived from the carrier handover timestamp. **FK → DimDate (inactive).** |
| `DeliveryDate` | Date | Hidden | Date-only value derived from the customer delivery timestamp. **FK → DimDate (inactive).** |
| `EstimatedDeliveryDate` | Date | Hidden | Date-only value derived from the estimated delivery timestamp. **FK → DimDate (inactive).** |

The original five timestamps retain time-of-day information. The five hidden aliases are produced with `Date.From` in Power Query; they support relationships to DimDate without removing timestamp precision from logistics calculations. Missing operational timestamps remain blank. PurchaseDate is the active calendar relationship; the other four are inactive.

### FactOrderItems

**Source:** `olist_order_items_dataset.csv`  
**Grain:** One item position in an order.  
**Logical key:** `order_id` + `order_item_id`

| Column | Data type | Visibility | Definition / usage |
|---|---|---|---|
| `order_id` | Text | Visible | Identifier of the order. **Composite key; FK → FactOrders.** |
| `order_item_id` | Whole number | Visible | Sequential item identifier within an order. **Composite key.** |
| `product_id` | Text | Hidden | Identifier of the product. **Foreign key → DimProducts.** |
| `seller_id` | Text | Hidden | Identifier of the seller. **Foreign key → DimSellers.** |
| `shipping_limit_date` | Date/time | Visible | Recorded deadline for the seller to hand the item over for shipping. |
| `price` | Fixed decimal number | Visible | Recorded merchandise price of the order item in Brazilian reais (BRL), excluding freight. **Monetary input (BRL).** |
| `freight_value` | Fixed decimal number | Visible | Recorded freight charge allocated to the order item in Brazilian reais (BRL). **Monetary input (BRL).** |

`price` and `freight_value` are item-level BRL amounts. They must not be treated as order-level values or joined directly to payment records without controlling the grain. Product and seller foreign keys are hidden in the field list; use the corresponding dimension fields for slicing.

### FactPayments

**Source:** `olist_order_payments_dataset.csv`  
**Grain:** One payment record in an order.  
**Logical key:** `order_id` + `payment_sequential`

| Column | Data type | Visibility | Definition / usage |
|---|---|---|---|
| `order_id` | Text | Visible | Identifier of the order. **Composite key; FK → FactOrders.** |
| `payment_sequential` | Whole number | Visible | Sequential identifier of a payment record within an order. **Composite key.** |
| `payment_type` | Text | Visible | Recorded payment method. |
| `payment_installments` | Whole number | Visible | Recorded number of payment installments. |
| `payment_value` | Fixed decimal number | Visible | Recorded payment transaction value in Brazilian reais (BRL). **Monetary input (BRL).** |

A single order may contain multiple payment records or methods. `payment_value` is a recorded transaction amount, not a merchandise-sales measure. The payment sequence is only unique within its order.

### FactReviews

**Source:** `olist_order_reviews_dataset.csv`  
**Grain:** One review–order record.  
**Logical key:** `review_id` + `order_id`

| Column | Data type | Visibility | Definition / usage |
|---|---|---|---|
| `review_id` | Text | Visible | Source review identifier; not necessarily unique across orders. **Composite key.** |
| `order_id` | Text | Visible | Identifier of the order. **Composite key; FK → FactOrders.** |
| `review_score` | Whole number | Visible | Customer review rating on a scale from 1 to 5. |
| `review_comment_title` | Text | Visible | Optional title of the customer review. |
| `review_comment_message` | Text | Visible | Optional text of the customer review. |
| `review_creation_date` | Date/time | Visible | Recorded review creation date and time. |
| `review_answer_timestamp` | Date/time | Visible | Recorded date and time when the customer answered the review survey. |

`review_id` alone is not unique in the source. Review counts and distinct orders with reviews are different metrics. Missing comment text is not equivalent to a missing review; a score may exist without a written comment.

## 5. Technical measure-hosting columns

Each of the following calculated tables contains a single hidden `Column` placeholder, generated by `ROW("Column", BLANK())`. Its purpose is to host and organize DAX measures; it is not a dimension, fact or business metric.

| Table | Column | Data type | Visibility | Default summarization |
|---|---|---|---|---|
| `M01 - Sales & Revenue` | `Column` | Whole number | Hidden | Sum |
| `M02 - Order Performance` | `Column` | Whole number | Hidden | Sum |
| `M03 - Logistics & Delivery` | `Column` | Whole number | Hidden | Sum |
| `M04 - Customer Behavior` | `Column` | Whole number | Hidden | Sum |
| `M05 - Customer Satisfaction` | `Column` | Whole number | Hidden | Sum |
| `M06 - Time Intelligence` | `Column` | Whole number | Hidden | Sum |
| `M07 - KPI Validation` | `Column` | Whole number | Hidden | Sum |

## 6. Usage rules and metadata controls

### Date and sorting conventions

| Display column | Sort by column |
|---|---|
| `DimDate[MonthName]` | `DimDate[MonthNumber]` |
| `DimDate[QuarterName]` | `DimDate[QuarterNumber]` |
| `DimDate[YearMonth]` | `DimDate[YearMonthSort]` |
| `DimDate[ISOYearWeek]` | `DimDate[ISOYearWeekSort]` |
| `DimDate[YearMonthShort]` | `DimDate[YearMonthSort]` |

Use DimDate for calendar slicing and time-series axes. The order timestamps remain available for elapsed-time calculations; alternative calendar relationships are activated by the relevant explicit DAX measures.

### Key and aggregation conventions

- Use dimension identifiers and attributes for product, seller and customer slicing. Hidden foreign keys remain available in the model for relationships and DAX.
- Use `customer_unique_id` for distinct-customer counts, and `customer_id` for the order-associated customer record.
- Preserve original transaction grains when combining financial and review metrics. Never assume that a payment, item or review record represents an entire order.
- Use explicit measures for sales, freight, payments, counts, rates and averages. Coordinates are geographic attributes and should not be summed.
- Keep missing values distinct from zero and from the explicit `unknown` category. The relevant exception-handling rules belong to the data preparation and measure definitions.

## 7. Metadata checks

The V20 metadata audit confirmed 80 described columns, 18 hidden columns, 73 business and analytical columns with no default aggregation, and the five sort mappings listed above. I cross-checked the field and relationship definitions with the saved model and the source key inventory. See [Validation](validation.md) for recorded results.


The model metadata was checked before the last visual-only refinements. Those refinements did not change the column definitions. For the original source fields and raw counts, see [Dataset](dataset.md).

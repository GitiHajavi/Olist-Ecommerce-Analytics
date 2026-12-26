# Dataset

[Back to project overview](../README.md)

## 1. Source and scope

This project uses the [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce), which contains anonymized historical marketplace transactions in Brazil.

Before defining any KPI, I checked what one row meant in each CSV. An order can have several items, payments and reviews, so treating those files as interchangeable would lead to double counting. That observation shaped the model.

| Attribute | Description |
|---|---|
| Data provider | Olist |
| Distribution platform | Kaggle |
| Geographic scope | Brazil |
| Purchase period (observed) | 4 September 2016 – 17 October 2018 |
| Latest estimated delivery date | 12 November 2018 |
| Currency | Brazilian real (BRL) |
| Source format | CSV |
| Number of source files | 9 |
| Local source directory | `data/raw/` |
| Source dataset license | See the [dataset page](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) and the project's separate data license documentation |

I profiled the nine local source CSVs before applying any Power Query transformations. Counts exclude headers; empty fields count as missing. I read identifiers as text, including postal prefixes, so leading zeros would not be lost. The local archive passed its integrity check; I did not compare its bytes with a fresh Kaggle download.

## 2. Source inventory and data grain

| Source file | Rows | Columns | Data grain |
|---|---:|---:|---|
| `olist_orders_dataset.csv` | 99,441 | 8 | One order |
| `olist_order_items_dataset.csv` | 112,650 | 7 | One item position within an order |
| `olist_order_payments_dataset.csv` | 103,886 | 5 | One payment record within an order |
| `olist_order_reviews_dataset.csv` | 99,224 | 7 | One review record identified by review ID and order ID |
| `olist_customers_dataset.csv` | 99,441 | 5 | One customer record associated with an order |
| `olist_products_dataset.csv` | 32,951 | 9 | One product |
| `olist_sellers_dataset.csv` | 3,095 | 4 | One seller |
| `olist_geolocation_dataset.csv` | 1,000,163 | 5 | One recorded postal-prefix geolocation observation |
| `product_category_name_translation.csv` | 71 | 2 | One Portuguese-to-English product category mapping |

These are raw source counts, not the final semantic model counts. In particular, the geolocation and category translation files are used for enrichment during data preparation rather than treated as additional transactional fact tables.

## 3. Source keys and uniqueness

I tested the candidate keys below against the raw files. Where one identifier was not enough, I checked a combination of fields instead of assuming the repeated identifier was an error.

| Source | Key / identifier | Distinct values or combinations | Duplicate rows beyond first occurrence | Assessment |
|---|---|---:|---:|---|
| Orders | `order_id` | 99,441 | 0 | Unique |
| Order items | `order_id` + `order_item_id` | 112,650 | 0 | Unique composite key |
| Payments | `order_id` + `payment_sequential` | 103,886 | 0 | Unique composite key |
| Reviews | `review_id` | 98,410 | 814 | Not unique |
| Reviews | `review_id` + `order_id` | 99,224 | 0 | Unique composite key |
| Customers | `customer_id` | 99,441 | 0 | Unique |
| Customers | `customer_unique_id` | 96,096 | 3,345 | Repeatable customer identifier |
| Products | `product_id` | 32,951 | 0 | Unique |
| Sellers | `seller_id` | 3,095 | 0 | Unique |
| Geolocation | `geolocation_zip_code_prefix` | 19,015 | 981,148 | Non-unique lookup attribute |
| Category translation | `product_category_name` | 71 | 0 | Unique |

None of these tested key fields contain empty values. Duplicate counts in this table refer to occurrences beyond the first within the specified key, not necessarily erroneous or identical records.

### Customer identity

I use `customer_id` to relate an order to its customer record, and `customer_unique_id` to count people across orders. The two fields answer different questions: one customer can have several order-associated records.

### Review identity

I kept the review–order combination as the logical key because `review_id` alone is not unique. The dataset has 99,224 distinct review–order records and 98,673 orders with at least one review.

## 4. Source relationships

The diagram below describes logical source links, not a prescription for physical joins or the final Power BI relationship configuration.

```mermaid
flowchart TD
    C[Customers] ---|customer_id| O[Orders]
    O ---|order_id| I[Order Items]
    O ---|order_id| P[Payments]
    O ---|order_id| R[Reviews]
    I ---|product_id| PR[Products]
    I ---|seller_id| S[Sellers]
    PR -.-|product_category_name| T[Category Translation]
    C -.-|customer_zip_code_prefix| G[Geolocation]
    S -.-|seller_zip_code_prefix| G
```

All non-empty foreign keys in the following transactional links matched their respective parent keys in the raw snapshot: orders to customers; items to orders, products and sellers; payments to orders; and reviews to orders.

However, the existence of valid child-to-parent keys does not imply that every parent order has child records.

| Order coverage | Orders with records | Orders without records |
|---|---:|---:|
| Items | 98,666 | 775 |
| Payments | 99,440 | 1 |
| Reviews | 98,673 | 768 |

I kept the four transactional tables separate. For instance, an order with multiple items and payment records could otherwise inflate both sales and payment totals when the tables are joined.

## 5. Temporal coverage

| Order timestamp | First non-empty value (date) | Last non-empty value (date) | Missing records |
|---|---|---|---:|
| Purchase | 2016-09-04 | 2018-10-17 | 0 |
| Approval | 2016-09-15 | 2018-09-03 | 160 |
| Carrier handover | 2016-10-08 | 2018-09-11 | 1,783 |
| Customer delivery | 2016-10-11 | 2018-10-17 | 2,965 |
| Estimated delivery | 2016-09-30 | 2018-11-12 | 0 |

Date ranges are observed minimum and maximum values, not evidence of complete daily or monthly transaction coverage. Missing operational timestamps must be interpreted in the context of order status and the specific duration being calculated. The detailed sales trend coverage rule and logistics exception treatment belong to the data preparation and measure documentation.

## 6. Initial data quality findings

| Observation | Raw-source result |
|---|---|
| Exact duplicate geolocation rows | 261,831 occurrences beyond the first |
| Duplicate full rows in other CSV files | 0 |
| Customer records without a matching raw geolocation prefix | 278 |
| Seller records without a matching raw geolocation prefix | 7 |
| Products without category, name length, description length and photo count | 610 records missing all four fields |
| Products with missing weight | 2 |
| Products with zero recorded weight | 4 |
| Non-empty product categories without an English mapping | 13 products across two categories |
| Credit-card payment records with zero installments | 2 |
| Payment records with zero recorded value | 9 (retained; see [Data cleaning](data-cleaning.md)) |
| Reviews without a comment title | 87,656 |
| Reviews without a comment message | 58,247 |

The two untranslated categories are `pc_gamer` (3 products) and `portateis_cozinha_e_preparadores_de_alimentos` (10 products). The category lookup contains 71 distinct Portuguese categories, while the product source contains 73 distinct non-empty categories.

Geolocation coverage above is calculated against the raw lookup, before coordinate cleaning and aggregation. It should not be confused with the final model's enrichment coverage. Missing review text does not necessarily mean a review is invalid: a numeric rating can exist without a written comment.

## 7. Analytical boundaries

I distinguish what the data directly measures from what can only be inferred from it:

- **Sales and payments:** item prices, freight charges and recorded payments represent different financial quantities. The dataset does not provide sufficient information to establish marketplace profit or recognized corporate revenue.
- **Geography:** postal-code coordinates are approximate location references. They cannot establish exact customer addresses or actual transport routes.
- **Customer behavior:** repeat purchasing is observed only within the available historical window; it is not a complete lifetime retention measure.
- **Customer satisfaction:** review records provide observed ratings, not a guaranteed representative sample of every customer experience.
- **Historical coverage:** the first and last observed dates do not establish that every intervening period is equally complete.

These boundaries matter when interpreting the results. The size of a dataset is not evidence that every business event was captured.

# DAX Measure Documentation

[Back to project overview](../README.md) · [Data dictionary](data-dictionary.md) · [Semantic model](semantic-model.md) · [Data cleaning](data-cleaning.md)

## 1. How I define measures

Before I write DAX, I want to know what is being counted, which records qualify, and what the denominator represents. For example, a change to the denominator of AOV can change the business question even if the formula still returns a plausible number.

I use 91 explicit measures, grouped into seven disconnected measure-hosting tables. This catalog keeps the original measure names and expressions so you can find them in the PBIX. Report labels are sometimes shorter or more precise than the model name: **Avg. Sales per Customer**, for instance, refers to `AverageRevenuePerCustomer`, which actually uses merchandise sales.

The expressions, descriptions, display folders, formats and visibility flags follow the saved TMDL definitions. Direct dependencies and column references describe the expressions themselves; they are not a complete runtime dependency graph. Recorded regression results are listed separately at the end.

## 2. Measure inventory

| Measure table | Measures | Visible | Hidden | Purpose |
|---|---:|---:|---:|---|
| M01 - Sales & Revenue | 18 | 17 | 1 | Merchandise sales, freight, payments, rankings and eligible monthly trends |
| M02 - Order Performance | 12 | 12 | 0 | Order counts, status composition and delivery rates |
| M03 - Logistics & Delivery | 18 | 18 | 0 | Fulfillment durations, delivery reliability and geography |
| M04 - Customer Behavior | 8 | 8 | 0 | Customer identity, acquisition, repeat purchases and customer value |
| M05 - Customer Satisfaction | 10 | 10 | 0 | Review coverage, scores, sentiment and delivery-related satisfaction |
| M06 - Time Intelligence | 19 | 19 | 0 | Period comparisons, cumulative and rolling measures, alternate dates |
| M07 - KPI Validation | 6 | 0 | 6 | Record completeness and diagnostic counts |
| **Total** | **91** | **84** | **7** | |

The hidden measures are `IsFullSalesTrendMonth` and the six M07 coverage measures. Hidden status affects discoverability in the field list, not their availability to existing visuals or other measures. Format strings below are model metadata, not a guarantee of the final visual-level number formatting.

## 3. Interpretation and filter-context rules

| Topic | Implementation and interpretation |
|---|---|
| Merchandise sales | `TotalSales` sums item price; freight is excluded and all order statuses are included. It is not recognized platform revenue or profit. |
| Payments and freight | Payments are recorded at payment grain; freight is recorded at item grain. Net discrepancy is payments minus sales and freight. The percentage denominator is sales plus freight, not payments. |
| Order value and customer value | `AverageOrderValue` uses all orders in context, including orders without items. `DeliveredAOV` uses delivered orders. `AverageRevenuePerCustomer` divides merchandise sales by distinct customers in context. |
| Freight per order | `AverageFreightPerOrder` uses distinct order IDs in `FactOrderItems`, not every order in `FactOrders`. |
| Filter direction | Customer and purchase-date filters propagate through `FactOrders` to child facts. Product and seller filters reach `FactOrderItems`, but do not automatically filter orders, payments or reviews. Payment type and review score do not automatically filter orders. Do not interpret ratios with mismatched numerator and denominator scopes as segment-specific order or customer metrics. |
| Status rates | Status counts use `KEEPFILTERS`; rates use the current order count as denominator. A status filter can make its corresponding rate 100%. Status share removes only the status-column filter. |
| Ranking | Category and seller ranks use `RANKX` with `ALL` on the ranked column and dense descending ranks; other filters remain applicable. They are not defined as ranks limited to the currently selected Top N. |
| Missing results | `DIVIDE` without an alternate result returns BLANK for zero or blank denominators. A blank is not necessarily a zero. Avoid forcing all missing results to zero. |
| Time intelligence | General M06 measures do not enforce full-month coverage. Their date context normally follows purchase date. Four event-date measures use `USERELATIONSHIP` to analyze alternate dates. |
| Review grain | Review score averages and sentiment rates operate at review-record grain; coverage uses distinct reviewed order IDs divided by orders. Multiple reviews per order are not collapsed. |
| Data quality | M07 counts and differences describe record coverage; they assume appropriate order-level filter context and the validated referential integrity. They are not universal measures of completeness under arbitrary child-fact filters. |

### 3.1 Logistics and geographic measures

The duration measures use elapsed time (fractional days or hours) from original timestamps, except delay classification and average delay, which compare date-only delivery and estimated delivery aliases. The dispatch interval is purchase to carrier handoff; processing is approval to carrier handoff. These overlap, so stage averages should not be added to estimate total fulfillment duration.

`AverageApprovalHours` and `MedianApprovalHours` explicitly require a nonblank approval timestamp; the stored formulas do not explicitly test for negative durations or a missing purchase timestamp. The source audit found no negative approval intervals. The dispatch calculation excludes negative intervals and requires a carrier timestamp; it relies on the observed completeness of purchase timestamps. Processing and shipping require both relevant endpoints and nonnegative intervals. The average, median and P90 delivery measures additionally require delivered status, both timestamps and a nonnegative interval. Other status-based measures do not automatically inherit this duration population.

The on-time and delayed rates use only delivered orders with both actual and estimated delivery dates. Eight delivered orders without actual delivery dates remain in `DeliveredOrders` but are excluded from these comparisons. The P90 uses the inclusive percentile function (`PERCENTILEX.INC`).

Shipping distance is the mean of item-level Haversine distances using ZIP-prefix coordinate estimates and Earth radius 6,371 km; missing coordinate pairs return blank and are excluded from the mean. It is not an order-weighted mean or an actual road route. `InterstateOrderRate` counts distinct orders with at least one valid cross-state item over distinct orders with at least one item with known customer and seller states. A multi-seller order is counted once in each relevant set.

### 3.2 Customer classification

`TotalCustomers` groups orders by `customer_unique_id`. `RepeatCustomers` counts customers with more than one order within the current context. `NewCustomers` compares each in-scope customer's first purchase (with the date dimension filter removed, while other applicable filters remain) with the selected dates; `ReturningCustomers` is the difference. Returning customers and repeat customers are not interchangeable. First purchase refers to observed data, not necessarily lifetime history. Customer counts are non-additive across months or states.

### 3.3 Sales trend eligibility

The detailed P02 monthly sales and AOV measures are deliberately separate from their unrestricted counterparts. `DimDate[IsSalesTrendEligibleMonth]` is a calculated column establishing source-level eligibility at refresh based on at least one order item on every calendar day. `IsFullSalesTrendMonth` also checks that the visible dates form a single complete calendar month. It rejects partial, non-contiguous, multiple-month and ineligible contexts. Eligibility is global rather than re-evaluated separately for each state or status.

`TrendSales` and `TrendAOV` return BLANK outside that scope. `TrendSalesYoYGrowth` retrieves the same complete prior-year month independently of the current date selection, preserving non-date filters; both months must be eligible and prior sales nonzero. The validated coverage is 18 months (February 2017–July 2018), of which six (February–July 2018) have comparable prior-year months. Daily item presence is a coverage proxy, not proof that all transactions are present. Unrestricted sales, AOV and general time intelligence remain available for other report purposes.

## 4. Complete measure catalog

Use the catalog below to look up a measure by name. Each entry includes the stored business definition, metadata, direct references and DAX expression. The technical helpers are included alongside the report-facing measures.

### M01 - Sales & Revenue

#### `TotalSales`

Total merchandise value across all order items within the current filter context, excluding freight charges and regardless of order status, expressed in Brazilian reais (BRL).

| Property | Value |
|---|---|
| Display folder | 01 - Revenue Overview |
| Visibility | Visible |
| Model format | `"R$"\ #,0.00;-"R$"\ #,0.00;"R$"\ #,0.00` |
| Direct measure dependencies | None |
| Explicit column references | `FactOrderItems[price]` |

```dax
TotalSales =
SUM(FactOrderItems[price])
```

#### `TotalFreight`

Total freight charges recorded across order items within the current filter context, expressed in Brazilian reais (BRL), regardless of order status.

| Property | Value |
|---|---|
| Display folder | 01 - Revenue Overview |
| Visibility | Visible |
| Model format | `"R$"\ #,0.00;-"R$"\ #,0.00;"R$"\ #,0.00` |
| Direct measure dependencies | None |
| Explicit column references | `FactOrderItems[freight_value]` |

```dax
TotalFreight =
SUM(FactOrderItems[freight_value])
```

#### `TotalPayments`

Total payment value recorded across all payment transactions within the current filter context, regardless of payment method or order status, expressed in Brazilian reais (BRL).

| Property | Value |
|---|---|
| Display folder | 01 - Revenue Overview |
| Visibility | Visible |
| Model format | `"R$"\ #,0.00;-"R$"\ #,0.00;"R$"\ #,0.00` |
| Direct measure dependencies | None |
| Explicit column references | `FactPayments[payment_value]` |

```dax
TotalPayments =
 SUM(FactPayments[payment_value])
```

#### `PaymentDiscrepancy`

Difference between total recorded payment value and the combined merchandise value and freight charges within the applicable filter context, expressed in Brazilian reais (BRL). Positive values indicate payments exceeding the combined amount, while negative values indicate a shortfall.

| Property | Value |
|---|---|
| Display folder | 04 - Financial Reconciliation |
| Visibility | Visible |
| Model format | `"R$"\ #,0.00;-"R$"\ #,0.00;"R$"\ #,0.00` |
| Direct measure dependencies | `TotalPayments`, `TotalSales`, `TotalFreight` |
| Explicit column references | None (see expression and measure dependencies) |

```dax
PaymentDiscrepancy =
[TotalPayments] - ([TotalSales] + [TotalFreight])
```

#### `PaymentDiscrepancyPct`

Percentage discrepancy between recorded payments and the combined merchandise value and freight charges, relative to the combined amount. Positive values indicate excess payments, while negative values indicate payment shortfalls.

| Property | Value |
|---|---|
| Display folder | 04 - Financial Reconciliation |
| Visibility | Visible |
| Model format | `0.00%;-0.00%;0.00%` |
| Direct measure dependencies | `PaymentDiscrepancy`, `TotalSales`, `TotalFreight` |
| Explicit column references | None (see expression and measure dependencies) |

```dax
PaymentDiscrepancyPct =
DIVIDE(
    [PaymentDiscrepancy],
    [TotalSales] + [TotalFreight]
)
```

#### `AverageOrderValue`

Average merchandise value per order within the current filter context, calculated by dividing total sales by the total number of orders, excluding freight charges and regardless of order status.

| Property | Value |
|---|---|
| Display folder | 02 - Order Value |
| Visibility | Visible |
| Model format | `"R$"\ #,0.00;-"R$"\ #,0.00;"R$"\ #,0.00` |
| Direct measure dependencies | `TotalSales`, `TotalOrders` |
| Explicit column references | None (see expression and measure dependencies) |

```dax
AverageOrderValue =
DIVIDE(
    [TotalSales],
    [TotalOrders]
)
```

#### `DeliveredSales`

Total merchandise value of orders with a delivered status within the applicable filter context, excluding freight charges, expressed in Brazilian reais (BRL).

| Property | Value |
|---|---|
| Display folder | 03 - Delivered Sales |
| Visibility | Visible |
| Model format | `"R$"\ #,0.00;-"R$"\ #,0.00;"R$"\ #,0.00` |
| Direct measure dependencies | `TotalSales` |
| Explicit column references | `FactOrders[order_status]` |

```dax
DeliveredSales =
CALCULATE(
    [TotalSales],
    KEEPFILTERS(
        FactOrders[order_status] = "delivered"
    )
)
```

#### `DeliveredAOV`

Average merchandise value per delivered order within the current filter context, calculated by dividing delivered sales by the number of delivered orders, excluding freight charges.

| Property | Value |
|---|---|
| Display folder | 03 - Delivered Sales |
| Visibility | Visible |
| Model format | `"R$"\ #,0.00;-"R$"\ #,0.00;"R$"\ #,0.00` |
| Direct measure dependencies | `DeliveredSales`, `DeliveredOrders` |
| Explicit column references | None (see expression and measure dependencies) |

```dax
DeliveredAOV =
DIVIDE(
    [DeliveredSales],
    [DeliveredOrders]
)
```

#### `SalesShareByCategory`

Calculates the percentage contribution of the current product category to total merchandise sales by removing the filter on the English product category name while preserving all other applicable filters. Excludes freight charges.

| Property | Value |
|---|---|
| Display folder | 05 - Product & Seller Performance |
| Visibility | Visible |
| Model format | `0.00%;-0.00%;0.00%` |
| Direct measure dependencies | `TotalSales` |
| Explicit column references | `DimProducts[product_category_name_english]` |

```dax
SalesShareByCategory =
DIVIDE(
    [TotalSales],
    CALCULATE(
        [TotalSales],
        REMOVEFILTERS(
            DimProducts[product_category_name_english]
        )
    )
)
```

#### `CategorySalesRank`

Ranks product categories by total merchandise sales in descending order, using dense ranking. The highest-selling category receives rank 1, and categories with equal sales receive the same rank without gaps in subsequent ranks. Returns blank when more than one category is in context.

| Property | Value |
|---|---|
| Display folder | 05 - Product & Seller Performance |
| Visibility | Visible |
| Model format | `0` |
| Direct measure dependencies | `TotalSales` |
| Explicit column references | `DimProducts[product_category_name_english]` |

```dax
CategorySalesRank =
IF(
    HASONEVALUE(DimProducts[product_category_name_english]),
    RANKX(
        ALL(DimProducts[product_category_name_english]),
        [TotalSales],
        ,
        DESC,
        DENSE
    )
)
```

#### `SellerSalesRank`

Ranks sellers by total merchandise sales in descending order, using dense ranking. The highest-selling seller receives rank 1, and sellers with equal sales receive the same rank without gaps in subsequent ranks. Returns blank unless exactly one seller is in context.

| Property | Value |
|---|---|
| Display folder | 05 - Product & Seller Performance |
| Visibility | Visible |
| Model format | `0` |
| Direct measure dependencies | `TotalSales` |
| Explicit column references | `DimSellers[seller_id]` |

```dax
SellerSalesRank =
IF(
    HASONEVALUE(DimSellers[seller_id]),
    RANKX(
        ALL(DimSellers[seller_id]),
        [TotalSales],
        ,
        DESC,
        DENSE
    )
)
```

#### `TotalUniqueProductsOrdered`

Counts the distinct product IDs recorded in order items within the current filter context, regardless of how many times each product appears across orders.

| Property | Value |
|---|---|
| Display folder | 05 - Product & Seller Performance |
| Visibility | Visible |
| Model format | `#,0` |
| Direct measure dependencies | None |
| Explicit column references | `FactOrderItems[product_id]` |

```dax
TotalUniqueProductsOrdered =
DISTINCTCOUNT(FactOrderItems[product_id])
```

#### `AverageSalesPerSeller`

Average merchandise sales value per active seller within the current filter context, calculated by dividing total sales by the number of distinct sellers associated with order items, excluding freight charges.

| Property | Value |
|---|---|
| Display folder | 05 - Product & Seller Performance |
| Visibility | Visible |
| Model format | `"R$"\ #,0.00;-"R$"\ #,0.00;"R$"\ #,0.00` |
| Direct measure dependencies | `TotalSales`, `TotalActiveSellers` |
| Explicit column references | None (see expression and measure dependencies) |

```dax
AverageSalesPerSeller =
DIVIDE(
    [TotalSales],
    [TotalActiveSellers]
)
```

#### `TotalActiveSellers`

Counts distinct sellers associated with at least one order item within the current filter context, regardless of order status. Excludes registered sellers with no associated order items in the selected context.

| Property | Value |
|---|---|
| Display folder | 05 - Product & Seller Performance |
| Visibility | Visible |
| Model format | `#,0` |
| Direct measure dependencies | None |
| Explicit column references | `FactOrderItems[seller_id]` |

```dax
TotalActiveSellers =
DISTINCTCOUNT(FactOrderItems[seller_id])
```

#### `IsFullSalesTrendMonth`

Determines whether the current filter context represents a single complete calendar month eligible for sales trend analysis. Validates both source-level daily order item coverage and the completeness of the user-selected date range. Returns FALSE for partial months, non-contiguous date selections, multiple-month contexts, and ineligible periods.

| Property | Value |
|---|---|
| Display folder | 06 - Sales Trend Analysis |
| Visibility | Hidden |
| Model format | `"""TRUE"";""TRUE"";""FALSE"""` |
| Direct measure dependencies | None |
| Explicit column references | `DimDate[Date]`, `DimDate[IsSalesTrendEligibleMonth]` |

```dax
IsFullSalesTrendMonth =
VAR FirstVisibleDate =
    MIN(DimDate[Date])

VAR LastVisibleDate =
    MAX(DimDate[Date])

VAR MonthStart =
    DATE(
        YEAR(FirstVisibleDate),
        MONTH(FirstVisibleDate),
        1
    )

VAR MonthEnd =
    EOMONTH(FirstVisibleDate, 0)

VAR VisibleDays =
    COUNTROWS(
        VALUES(DimDate[Date])
    )

VAR CalendarDays =
    DAY(MonthEnd)

VAR IsEligible =
    SELECTEDVALUE(
        DimDate[IsSalesTrendEligibleMonth],
        FALSE()
    )

RETURN
    NOT ISBLANK(FirstVisibleDate)
        && IsEligible
        && FirstVisibleDate = MonthStart
        && LastVisibleDate = MonthEnd
        && VisibleDays = CalendarDays
```

#### `TrendSales`

Returns total merchandise sales for complete calendar months eligible for trend analysis. Excludes months with incomplete daily order item coverage and months partially selected through date filters. Preserves non-date filter context.

| Property | Value |
|---|---|
| Display folder | 06 - Sales Trend Analysis |
| Visibility | Visible |
| Model format | `"R$"\ #,0.00;-"R$"\ #,0.00;"R$"\ #,0.00` |
| Direct measure dependencies | `IsFullSalesTrendMonth`, `TotalSales` |
| Explicit column references | None (see expression and measure dependencies) |

```dax
TrendSales =
IF(
    [IsFullSalesTrendMonth],
    [TotalSales],
    BLANK()
)
```

#### `TrendAOV`

Returns average order value for complete calendar months eligible for trend analysis, calculated as total merchandise sales divided by total orders. Excludes incomplete source periods and partially selected calendar months while preserving non-date filter context.

| Property | Value |
|---|---|
| Display folder | 06 - Sales Trend Analysis |
| Visibility | Visible |
| Model format | `"R$"\ #,0.00;-"R$"\ #,0.00;"R$"\ #,0.00` |
| Direct measure dependencies | `IsFullSalesTrendMonth`, `TotalSales`, `TotalOrders` |
| Explicit column references | None (see expression and measure dependencies) |

```dax
TrendAOV =
IF(
    [IsFullSalesTrendMonth],
    DIVIDE(
        [TotalSales],
        [TotalOrders]
    ),
    BLANK()
)
```

#### `TrendSalesYoYGrowth`

Calculates year-over-year merchandise sales growth for comparable and complete calendar months. Returns blank when either the current or prior-year month is ineligible, sales are missing, or prior-year sales equal zero. Retrieves the corresponding prior-year month independently of the current date selection while preserving all non-date filters.

| Property | Value |
|---|---|
| Display folder | 06 - Sales Trend Analysis |
| Visibility | Visible |
| Model format | `0.00%;-0.00%;0.00%` |
| Direct measure dependencies | `TrendSales` |
| Explicit column references | `DimDate[Date]` |

```dax
TrendSalesYoYGrowth =
VAR CurrentSales =
    [TrendSales]

VAR CurrentDate =
    MAX(DimDate[Date])

VAR PreviousYearStart =
    EOMONTH(CurrentDate, -13) + 1

VAR PreviousYearEnd =
    EOMONTH(CurrentDate, -12)

VAR PreviousYearSales =
    CALCULATE(
        [TrendSales],
        FILTER(
            ALL(DimDate),
            DimDate[Date] >= PreviousYearStart
                && DimDate[Date] <= PreviousYearEnd
        )
    )

RETURN
    IF(
        NOT ISBLANK(CurrentSales)
            && NOT ISBLANK(PreviousYearSales)
            && PreviousYearSales <> 0,
        DIVIDE(
            CurrentSales - PreviousYearSales,
            PreviousYearSales
        ),
        BLANK()
    )
```

### M02 - Order Performance

#### `TotalOrders`

Counts the total number of orders within the current filter context, regardless of order status. Each row in the orders fact table represents one unique order.

| Property | Value |
|---|---|
| Display folder | 01 - Order Volume |
| Visibility | Visible |
| Model format | `#,0` |
| Direct measure dependencies | None |
| Explicit column references | None (see expression and measure dependencies) |

```dax
TotalOrders =
COUNTROWS(FactOrders)
```

#### `TotalItemsOrdered`

Counts the total number of order item records within the current filter context, including repeated occurrences of the same product within or across orders.

| Property | Value |
|---|---|
| Display folder | 01 - Order Volume |
| Visibility | Visible |
| Model format | `#,0` |
| Direct measure dependencies | None |
| Explicit column references | None (see expression and measure dependencies) |

```dax
TotalItemsOrdered =
COUNTROWS(FactOrderItems)
```

#### `DeliveredOrders`

Counts orders with a delivered status within the applicable filter context, representing orders successfully delivered to customers.

| Property | Value |
|---|---|
| Display folder | 02 - Delivery Performance |
| Visibility | Visible |
| Model format | `#,0` |
| Direct measure dependencies | `TotalOrders` |
| Explicit column references | `FactOrders[order_status]` |

```dax
DeliveredOrders =
CALCULATE(
    [TotalOrders],
    KEEPFILTERS(
        FactOrders[order_status] = "delivered"
    )
)
```

#### `OrderDeliveryRate`

Percentage of registered orders with a delivered status, calculated by dividing the number of delivered orders by the total number of orders within the applicable filter context. Measures overall order fulfillment performance.

| Property | Value |
|---|---|
| Display folder | 02 - Delivery Performance |
| Visibility | Visible |
| Model format | `0.00%;-0.00%;0.00%` |
| Direct measure dependencies | `DeliveredOrders`, `TotalOrders` |
| Explicit column references | None (see expression and measure dependencies) |

```dax
OrderDeliveryRate =
DIVIDE(
    [DeliveredOrders],
    [TotalOrders]
)
```

#### `CanceledOrders`

Counts orders with a status of "canceled" within the current filter context, preserving existing order status filters through KEEPFILTERS.

| Property | Value |
|---|---|
| Display folder | 03 - Cancellation & Unavailability |
| Visibility | Visible |
| Model format | `#,0` |
| Direct measure dependencies | `TotalOrders` |
| Explicit column references | `FactOrders[order_status]` |

```dax
CanceledOrders =
CALCULATE(
    [TotalOrders],
    KEEPFILTERS(
        FactOrders[order_status] = "canceled"
    )
)
```

#### `UnavailableOrders`

Counts orders with an unavailable status within the applicable filter context, representing orders classified as unavailable in the source system.

| Property | Value |
|---|---|
| Display folder | 03 - Cancellation & Unavailability |
| Visibility | Visible |
| Model format | `#,0` |
| Direct measure dependencies | `TotalOrders` |
| Explicit column references | `FactOrders[order_status]` |

```dax
UnavailableOrders =
CALCULATE(
    [TotalOrders],
    KEEPFILTERS(
        FactOrders[order_status] = "unavailable"
    )
)
```

#### `PendingOrders`

Counts orders classified as pending fulfillment based on their recorded status: created, approved, invoiced, processing, or shipped. Excludes delivered, canceled, and unavailable orders.

| Property | Value |
|---|---|
| Display folder | 04 - Order Status & Composition |
| Visibility | Visible |
| Model format | `#,0` |
| Direct measure dependencies | `TotalOrders` |
| Explicit column references | `FactOrders[order_status]` |

```dax
PendingOrders =
CALCULATE(
    [TotalOrders],
    KEEPFILTERS(
        FactOrders[order_status] IN {
            "created",
            "approved",
            "processing",
            "invoiced",
            "shipped"
        }
    )
)
```

#### `CancellationRate`

Percentage of registered orders with a canceled status, calculated by dividing the number of canceled orders by the total number of orders within the applicable filter context.

| Property | Value |
|---|---|
| Display folder | 03 - Cancellation & Unavailability |
| Visibility | Visible |
| Model format | `0.00%;-0.00%;0.00%` |
| Direct measure dependencies | `CanceledOrders`, `TotalOrders` |
| Explicit column references | None (see expression and measure dependencies) |

```dax
CancellationRate =
DIVIDE(
    [CanceledOrders],
    [TotalOrders]
)
```

#### `UnavailableRate`

Percentage of registered orders with an unavailable status, calculated by dividing the number of unavailable orders by the total number of orders within the applicable filter context.

| Property | Value |
|---|---|
| Display folder | 03 - Cancellation & Unavailability |
| Visibility | Visible |
| Model format | `0.00%;-0.00%;0.00%` |
| Direct measure dependencies | `UnavailableOrders`, `TotalOrders` |
| Explicit column references | None (see expression and measure dependencies) |

```dax
UnavailableRate =
DIVIDE(
    [UnavailableOrders],
    [TotalOrders]
)
```

#### `PendingOrderRate`

Percentage of registered orders in pending fulfillment stages, calculated by dividing the number of pending orders by the total number of orders within the applicable filter context.

| Property | Value |
|---|---|
| Display folder | 04 - Order Status & Composition |
| Visibility | Visible |
| Model format | `0.00%;-0.00%;0.00%` |
| Direct measure dependencies | `PendingOrders`, `TotalOrders` |
| Explicit column references | None (see expression and measure dependencies) |

```dax
PendingOrderRate =
DIVIDE(
    [PendingOrders],
    [TotalOrders]
)
```

#### `AverageItemsPerOrder`

Average number of ordered items per registered order within the applicable filter context, calculated by dividing the total number of order items by the total number of orders, including orders without associated items.

| Property | Value |
|---|---|
| Display folder | 04 - Order Status & Composition |
| Visibility | Visible |
| Model format | `#,0.00` |
| Direct measure dependencies | `TotalItemsOrdered`, `TotalOrders` |
| Explicit column references | None (see expression and measure dependencies) |

```dax
AverageItemsPerOrder =
DIVIDE(
    [TotalItemsOrdered],
    [TotalOrders]
)
```

#### `OrderStatusShare`

Percentage contribution of each order status to the total number of orders, calculated by removing the order status filter from the denominator while preserving all other applicable filters.

| Property | Value |
|---|---|
| Display folder | 04 - Order Status & Composition |
| Visibility | Visible |
| Model format | `0.00%;-0.00%;0.00%` |
| Direct measure dependencies | `TotalOrders` |
| Explicit column references | `FactOrders[order_status]` |

```dax
OrderStatusShare =
DIVIDE(
    [TotalOrders],
    CALCULATE(
        [TotalOrders],
        REMOVEFILTERS(FactOrders[order_status])
    )
)
```

### M03 - Logistics & Delivery

#### `AverageApprovalHours`

Average elapsed time in hours between order placement and order approval within the current filter context. Excludes orders without a recorded approval timestamp.

| Property | Value |
|---|---|
| Display folder | 01 - Approval Time |
| Visibility | Visible |
| Model format | `#,0.00` |
| Direct measure dependencies | None |
| Explicit column references | `FactOrders[order_approved_at]`, `FactOrders[order_purchase_timestamp]` |

```dax
AverageApprovalHours =
AVERAGEX(
    FILTER(
        FactOrders,
        NOT ISBLANK(FactOrders[order_approved_at])
    ),
    (
        FactOrders[order_approved_at] -
        FactOrders[order_purchase_timestamp]
    ) * 24
)
```

#### `MedianApprovalHours`

Median elapsed time in hours between order placement and order approval within the current filter context. Excludes orders without a recorded approval timestamp and provides a measure of typical approval duration that is less sensitive to extreme values.

| Property | Value |
|---|---|
| Display folder | 01 - Approval Time |
| Visibility | Visible |
| Model format | `#,0.00` |
| Direct measure dependencies | None |
| Explicit column references | `FactOrders[order_approved_at]`, `FactOrders[order_purchase_timestamp]` |

```dax
MedianApprovalHours =
MEDIANX(
    FILTER(
        FactOrders,
        NOT ISBLANK(FactOrders[order_approved_at])
    ),
    (
        FactOrders[order_approved_at] -
        FactOrders[order_purchase_timestamp]
    ) * 24
)
```

#### `AverageDispatchDays`

Calculates the average elapsed time in fractional days between order placement and handover to the shipping carrier within the current filter context. Excludes orders without a recorded carrier handover timestamp and orders with negative dispatch durations.

| Property | Value |
|---|---|
| Display folder | 02 - Processing & Shipping Time |
| Visibility | Visible |
| Model format | `#,0.00` |
| Direct measure dependencies | None |
| Explicit column references | `FactOrders[order_delivered_carrier_date]`, `FactOrders[order_purchase_timestamp]` |

```dax
AverageDispatchDays =
AVERAGEX(
    FILTER(
        FactOrders,
        NOT ISBLANK(
            FactOrders[order_delivered_carrier_date]
        )
            && FactOrders[order_delivered_carrier_date]
                >= FactOrders[order_purchase_timestamp]
    ),
    CONVERT(
        FactOrders[order_delivered_carrier_date]
            - FactOrders[order_purchase_timestamp],
        DOUBLE
    )
)
```

#### `AverageProcessingDays`

Calculates the average elapsed time in fractional days between order approval and handover to the shipping carrier within the current filter context. Excludes orders with missing approval or carrier handover timestamps and orders with negative processing durations.

| Property | Value |
|---|---|
| Display folder | 02 - Processing & Shipping Time |
| Visibility | Visible |
| Model format | `#,0.00` |
| Direct measure dependencies | None |
| Explicit column references | `FactOrders[order_approved_at]`, `FactOrders[order_delivered_carrier_date]` |

```dax
AverageProcessingDays =
AVERAGEX(
    FILTER(
        FactOrders,
        NOT ISBLANK(FactOrders[order_approved_at])
            && NOT ISBLANK(
                FactOrders[order_delivered_carrier_date]
            )
            && FactOrders[order_delivered_carrier_date]
                >= FactOrders[order_approved_at]
    ),
    CONVERT(
        FactOrders[order_delivered_carrier_date]
            - FactOrders[order_approved_at],
        DOUBLE
    )
)
```

#### `AverageShippingDays`

Calculates the average elapsed time in fractional days between handover to the shipping carrier and final delivery to the customer within the current filter context. Excludes orders with missing carrier handover or customer delivery timestamps and orders with negative shipping durations.

| Property | Value |
|---|---|
| Display folder | 02 - Processing & Shipping Time |
| Visibility | Visible |
| Model format | `#,0.00` |
| Direct measure dependencies | None |
| Explicit column references | `FactOrders[order_delivered_carrier_date]`, `FactOrders[order_delivered_customer_date]` |

```dax
AverageShippingDays =
AVERAGEX(
    FILTER(
        FactOrders,
        NOT ISBLANK(
            FactOrders[order_delivered_carrier_date]
        )
            && NOT ISBLANK(
                FactOrders[order_delivered_customer_date]
            )
            && FactOrders[order_delivered_customer_date]
                >= FactOrders[order_delivered_carrier_date]
    ),
    CONVERT(
        FactOrders[order_delivered_customer_date]
            - FactOrders[order_delivered_carrier_date],
        DOUBLE
    )
)
```

#### `AverageDeliveryDays`

Calculates the average elapsed time in fractional days between the purchase timestamp and the actual customer delivery timestamp for delivered orders within the current filter context. Excludes orders with missing timestamps, non-delivered statuses, or negative delivery durations.

| Property | Value |
|---|---|
| Display folder | 03 - Delivery Duration |
| Visibility | Visible |
| Model format | `#,0.00` |
| Direct measure dependencies | None |
| Explicit column references | `FactOrders[order_status]`, `FactOrders[order_purchase_timestamp]`, `FactOrders[order_delivered_customer_date]` |

```dax
AverageDeliveryDays =
VAR ValidOrders =
    FILTER(
        FactOrders,
        FactOrders[order_status] = "delivered"
            && NOT ISBLANK(FactOrders[order_purchase_timestamp])
            && NOT ISBLANK(FactOrders[order_delivered_customer_date])
            && FactOrders[order_delivered_customer_date]
                >= FactOrders[order_purchase_timestamp]
    )
RETURN
    AVERAGEX(
        ValidOrders,
        CONVERT(
            FactOrders[order_delivered_customer_date]
                - FactOrders[order_purchase_timestamp],
            DOUBLE
        )
    )
```

#### `MedianDeliveryDays`

Calculates the median (50th percentile) elapsed time in fractional days between the purchase timestamp and the actual customer delivery timestamp for delivered orders within the current filter context. Excludes orders with missing timestamps, non-delivered statuses, or negative delivery durations.

| Property | Value |
|---|---|
| Display folder | 03 - Delivery Duration |
| Visibility | Visible |
| Model format | `#,0.00` |
| Direct measure dependencies | None |
| Explicit column references | `FactOrders[order_status]`, `FactOrders[order_purchase_timestamp]`, `FactOrders[order_delivered_customer_date]` |

```dax
MedianDeliveryDays =
VAR ValidOrders =
    FILTER(
        FactOrders,
        FactOrders[order_status] = "delivered"
            && NOT ISBLANK(FactOrders[order_purchase_timestamp])
            && NOT ISBLANK(FactOrders[order_delivered_customer_date])
            && FactOrders[order_delivered_customer_date]
                >= FactOrders[order_purchase_timestamp]
    )
RETURN
    MEDIANX(
        ValidOrders,
        CONVERT(
            FactOrders[order_delivered_customer_date]
                - FactOrders[order_purchase_timestamp],
            DOUBLE
        )
    )
```

#### `P90DeliveryDays`

Calculates the 90th percentile of elapsed time in fractional days between the purchase timestamp and the actual customer delivery timestamp for delivered orders within the current filter context, using inclusive percentile interpolation. Excludes orders with missing timestamps, non-delivered statuses, or negative delivery durations.

| Property | Value |
|---|---|
| Display folder | 03 - Delivery Duration |
| Visibility | Visible |
| Model format | `#,0.00` |
| Direct measure dependencies | None |
| Explicit column references | `FactOrders[order_status]`, `FactOrders[order_purchase_timestamp]`, `FactOrders[order_delivered_customer_date]` |

```dax
P90DeliveryDays =
VAR ValidOrders =
    FILTER(
        FactOrders,
        FactOrders[order_status] = "delivered"
            && NOT ISBLANK(FactOrders[order_purchase_timestamp])
            && NOT ISBLANK(FactOrders[order_delivered_customer_date])
            && FactOrders[order_delivered_customer_date]
                >= FactOrders[order_purchase_timestamp]
    )
RETURN
    PERCENTILEX.INC(
        ValidOrders,
        CONVERT(
            FactOrders[order_delivered_customer_date]
                - FactOrders[order_purchase_timestamp],
            DOUBLE
        ),
        0.9
    )
```

#### `AverageDelayDays`

Average delivery delay in calendar days among orders delivered after their estimated delivery date. Includes only orders with a delivered status and valid actual and estimated delivery dates. Early and on-time deliveries are excluded.

| Property | Value |
|---|---|
| Display folder | 04 - Delivery Reliability |
| Visibility | Visible |
| Model format | `#,0.00` |
| Direct measure dependencies | None |
| Explicit column references | `FactOrders[order_status]`, `FactOrders[DeliveryDate]`, `FactOrders[EstimatedDeliveryDate]` |

```dax
AverageDelayDays =
AVERAGEX(
    FILTER(
        FactOrders,
        FactOrders[order_status] = "delivered" &&
        NOT ISBLANK(FactOrders[DeliveryDate]) &&
        NOT ISBLANK(FactOrders[EstimatedDeliveryDate]) &&
        FactOrders[DeliveryDate] >
        FactOrders[EstimatedDeliveryDate]
    ),
    FactOrders[DeliveryDate] -
    FactOrders[EstimatedDeliveryDate]
)
```

#### `DelayedOrders`

Counts delivered orders whose actual delivery date is later than the estimated delivery date. Excludes orders with missing actual or estimated delivery dates. Delivery performance is evaluated at calendar-day granularity.

| Property | Value |
|---|---|
| Display folder | 04 - Delivery Reliability |
| Visibility | Visible |
| Model format | `#,0` |
| Direct measure dependencies | `TotalOrders` |
| Explicit column references | `FactOrders[order_status]`, `FactOrders[DeliveryDate]`, `FactOrders[EstimatedDeliveryDate]` |

```dax
DelayedOrders =
CALCULATE(
    [TotalOrders],
    FILTER(
        FactOrders,
        FactOrders[order_status] = "delivered" &&
        NOT ISBLANK(FactOrders[DeliveryDate]) &&
        NOT ISBLANK(FactOrders[EstimatedDeliveryDate]) &&
        FactOrders[DeliveryDate] >
        FactOrders[EstimatedDeliveryDate]
    )
)
```

#### `LateDeliveryRate`

Percentage of eligible delivered orders received after their estimated delivery date, calculated by dividing delayed orders by the combined number of delayed and on-time orders.

| Property | Value |
|---|---|
| Display folder | 04 - Delivery Reliability |
| Visibility | Visible |
| Model format | `0.00%;-0.00%;0.00%` |
| Direct measure dependencies | `DelayedOrders`, `OnTimeOrders` |
| Explicit column references | None (see expression and measure dependencies) |

```dax
LateDeliveryRate =
DIVIDE(
    [DelayedOrders],
    [DelayedOrders] + [OnTimeOrders]
)
```

#### `OnTimeDeliveryRate`

Percentage of eligible delivered orders received on or before their estimated delivery date, calculated by dividing on-time orders by the combined number of delayed and on-time orders.

| Property | Value |
|---|---|
| Display folder | 04 - Delivery Reliability |
| Visibility | Visible |
| Model format | `0.00%;-0.00%;0.00%` |
| Direct measure dependencies | `OnTimeOrders`, `DelayedOrders` |
| Explicit column references | None (see expression and measure dependencies) |

```dax
OnTimeDeliveryRate =
DIVIDE(
    [OnTimeOrders],
    [DelayedOrders] + [OnTimeOrders]
)
```

#### `OnTimeOrders`

Counts delivered orders whose actual delivery date is on or before the estimated delivery date. Includes early deliveries and excludes orders with missing actual or estimated delivery dates. Delivery performance is evaluated at calendar-day granularity.

| Property | Value |
|---|---|
| Display folder | 04 - Delivery Reliability |
| Visibility | Visible |
| Model format | `#,0` |
| Direct measure dependencies | `TotalOrders` |
| Explicit column references | `FactOrders[order_status]`, `FactOrders[DeliveryDate]`, `FactOrders[EstimatedDeliveryDate]` |

```dax
OnTimeOrders =
CALCULATE(
    [TotalOrders],
    FILTER(
        FactOrders,
        FactOrders[order_status] = "delivered" &&
        NOT ISBLANK(FactOrders[DeliveryDate]) &&
        NOT ISBLANK(FactOrders[EstimatedDeliveryDate]) &&
        FactOrders[DeliveryDate] <=
        FactOrders[EstimatedDeliveryDate]
    )
)
```

#### `AverageFreightPerItem`

Average recorded freight charge per ordered item within the current filter context, calculated by dividing total freight charges by the total number of order items. Expressed in Brazilian reais (BRL).

| Property | Value |
|---|---|
| Display folder | 05 - Freight & Geography |
| Visibility | Visible |
| Model format | `"R$"\ #,0.00;-"R$"\ #,0.00;"R$"\ #,0.00` |
| Direct measure dependencies | `TotalFreight`, `TotalItemsOrdered` |
| Explicit column references | None (see expression and measure dependencies) |

```dax
AverageFreightPerItem =
DIVIDE(
    [TotalFreight],
    [TotalItemsOrdered]
)
```

#### `AverageFreightPerOrder`

Average recorded freight charge per order containing at least one order item within the current filter context. Calculated by dividing total freight charges by the number of distinct orders represented in the order items fact table.

| Property | Value |
|---|---|
| Display folder | 05 - Freight & Geography |
| Visibility | Visible |
| Model format | `"R$"\ #,0.00;-"R$"\ #,0.00;"R$"\ #,0.00` |
| Direct measure dependencies | `TotalFreight` |
| Explicit column references | `FactOrderItems[order_id]` |

```dax
AverageFreightPerOrder =
DIVIDE(
    [TotalFreight],
    DISTINCTCOUNT(FactOrderItems[order_id])
)
```

#### `AverageShippingDistanceKm`

Item-weighted average great-circle distance between seller and customer locations, calculated using the Haversine formula and geographic coordinates. Excludes items with missing coordinates. Expressed in kilometers (km) and does not represent actual transportation route distance.

| Property | Value |
|---|---|
| Display folder | 05 - Freight & Geography |
| Visibility | Visible |
| Model format | `#,0.00` |
| Direct measure dependencies | None |
| Explicit column references | `DimCustomers[customer_latitude]`, `DimCustomers[customer_longitude]`, `DimSellers[seller_latitude]`, `DimSellers[seller_longitude]` |

```dax
AverageShippingDistanceKm =
AVERAGEX(
    FactOrderItems,

    VAR CustomerLat =
        RELATED(DimCustomers[customer_latitude])
    VAR CustomerLon =
        RELATED(DimCustomers[customer_longitude])
    VAR SellerLat =
        RELATED(DimSellers[seller_latitude])
    VAR SellerLon =
        RELATED(DimSellers[seller_longitude])

    VAR Lat1 = RADIANS(CustomerLat)
    VAR Lat2 = RADIANS(SellerLat)
    VAR DeltaLat = RADIANS(SellerLat - CustomerLat)
    VAR DeltaLon = RADIANS(SellerLon - CustomerLon)

    VAR A =
        POWER(SIN(DeltaLat / 2), 2) +
        COS(Lat1) * COS(Lat2) *
        POWER(SIN(DeltaLon / 2), 2)

    RETURN
        IF(
            NOT ISBLANK(CustomerLat) &&
            NOT ISBLANK(CustomerLon) &&
            NOT ISBLANK(SellerLat) &&
            NOT ISBLANK(SellerLon),
            2 * 6371 *
            ASIN(SQRT(MIN(1, MAX(0, A))))
        )
)
```

#### `FreightToSalesRatio`

Ratio of total recorded freight charges to total merchandise sales within the current filter context, expressed as a percentage. Indicates the relative magnitude of shipping charges compared with merchandise value.

| Property | Value |
|---|---|
| Display folder | 05 - Freight & Geography |
| Visibility | Visible |
| Model format | `0.00%;-0.00%;0.00%` |
| Direct measure dependencies | `TotalFreight`, `TotalSales` |
| Explicit column references | None (see expression and measure dependencies) |

```dax
FreightToSalesRatio =
DIVIDE(
    [TotalFreight],
    [TotalSales]
)
```

#### `InterstateOrderRate`

Percentage of eligible orders containing at least one order item associated with a seller located in a different state from the customer. The denominator includes distinct orders with at least one item having both customer and seller state information.

| Property | Value |
|---|---|
| Display folder | 05 - Freight & Geography |
| Visibility | Visible |
| Model format | `0.00%;-0.00%;0.00%` |
| Direct measure dependencies | None |
| Explicit column references | `DimCustomers[customer_state]`, `DimSellers[seller_state]`, `FactOrderItems[order_id]` |

```dax
InterstateOrderRate =
VAR ValidItems =
    FILTER(
        FactOrderItems,
        NOT ISBLANK(RELATED(DimCustomers[customer_state])) &&
        NOT ISBLANK(RELATED(DimSellers[seller_state]))
    )

VAR InterstateItems =
    FILTER(
        ValidItems,
        RELATED(DimCustomers[customer_state]) <>
        RELATED(DimSellers[seller_state])
    )

RETURN
    DIVIDE(
        COUNTROWS(
            SUMMARIZE(
                InterstateItems,
                FactOrderItems[order_id]
            )
        ),
        COUNTROWS(
            SUMMARIZE(
                ValidItems,
                FactOrderItems[order_id]
            )
        )
    )
```

### M04 - Customer Behavior

#### `TotalCustomers`

Counts distinct customers associated with at least one registered order within the current filter context, regardless of order status. Uses customer_unique_id to identify individual customers across multiple orders rather than order-specific customer identifiers.

| Property | Value |
|---|---|
| Display folder | 01 - Customer Base |
| Visibility | Visible |
| Model format | `#,0` |
| Direct measure dependencies | None |
| Explicit column references | `DimCustomers[customer_unique_id]` |

```dax
TotalCustomers =
COUNTROWS(
    SUMMARIZE(
        FactOrders,
        DimCustomers[customer_unique_id]
    )
)
```

#### `AverageRevenuePerCustomer`

Average merchandise sales value per distinct customer within the applicable filter context, calculated by dividing total sales by total customers. Excludes freight charges and is expressed in Brazilian reais (BRL).

| Property | Value |
|---|---|
| Display folder | 04 - Customer Value |
| Visibility | Visible |
| Model format | `"R$"\ #,0.00;-"R$"\ #,0.00;"R$"\ #,0.00` |
| Direct measure dependencies | `TotalSales`, `TotalCustomers` |
| Explicit column references | None (see expression and measure dependencies) |

```dax
AverageRevenuePerCustomer =
DIVIDE(
    [TotalSales],
    [TotalCustomers]
)
```

#### `AverageOrdersPerCustomer`

Average number of registered orders per distinct customer within the current filter context, calculated by dividing total orders by total customers, regardless of order status.

| Property | Value |
|---|---|
| Display folder | 04 - Customer Value |
| Visibility | Visible |
| Model format | `0.00` |
| Direct measure dependencies | `TotalOrders`, `TotalCustomers` |
| Explicit column references | None (see expression and measure dependencies) |

```dax
AverageOrdersPerCustomer =
DIVIDE(
    [TotalOrders],
    [TotalCustomers]
)
```

#### `AverageItemsPerCustomer`

Average number of ordered items per distinct customer within the applicable filter context, calculated by dividing the total number of order items by the total number of customers.

| Property | Value |
|---|---|
| Display folder | 04 - Customer Value |
| Visibility | Visible |
| Model format | `#,0.00` |
| Direct measure dependencies | `TotalItemsOrdered`, `TotalCustomers` |
| Explicit column references | None (see expression and measure dependencies) |

```dax
AverageItemsPerCustomer =
DIVIDE(
    [TotalItemsOrdered],
    [TotalCustomers]
)
```

#### `NewCustomers`

Counts distinct customers whose first recorded order in the available historical data falls within the selected date range. The first order date is determined independently of the current date filter while retaining other applicable filters.

| Property | Value |
|---|---|
| Display folder | 02 - Customer Acquisition & Retention |
| Visibility | Visible |
| Model format | `#,0` |
| Direct measure dependencies | None |
| Explicit column references | `DimDate[Date]`, `DimCustomers[customer_unique_id]`, `FactOrders[PurchaseDate]` |

```dax
NewCustomers =
VAR SelectedDates =
    VALUES(DimDate[Date])

VAR CustomersInScope =
    SUMMARIZE(
        FactOrders,
        DimCustomers[customer_unique_id]
    )

RETURN
    COUNTROWS(
        FILTER(
            CustomersInScope,
            VAR FirstPurchase =
                CALCULATE(
                    MIN(FactOrders[PurchaseDate]),
                    REMOVEFILTERS(DimDate)
                )
            RETURN
                FirstPurchase IN SelectedDates
        )
    )
```

#### `ReturningCustomers`

Counts distinct customers with orders in the selected period whose first recorded order occurred before that period. Calculated as the difference between total customers and new customers.

| Property | Value |
|---|---|
| Display folder | 02 - Customer Acquisition & Retention |
| Visibility | Visible |
| Model format | `0` |
| Direct measure dependencies | `TotalCustomers`, `NewCustomers` |
| Explicit column references | None (see expression and measure dependencies) |

```dax
ReturningCustomers =
[TotalCustomers] - [NewCustomers]
```

#### `RepeatCustomers`

Counts distinct customers associated with more than one registered order within the current filter context. Identifies repeat ordering behavior during the selected period, regardless of order status.

| Property | Value |
|---|---|
| Display folder | 03 - Repeat Purchase |
| Visibility | Visible |
| Model format | `#,0` |
| Direct measure dependencies | `TotalOrders` |
| Explicit column references | `DimCustomers[customer_unique_id]` |

```dax
RepeatCustomers =
VAR CustomersInScope =
    SUMMARIZE(
        FactOrders,
        DimCustomers[customer_unique_id]
    )

VAR CustomerOrders =
    ADDCOLUMNS(
        CustomersInScope,
        "@OrderCount",
        CALCULATE([TotalOrders])
    )

RETURN
    COUNTROWS(
        FILTER(
            CustomerOrders,
            [@OrderCount] > 1
        )
    )
```

#### `RepeatPurchaseRate`

Percentage of customers associated with more than one registered order within the current filter context, calculated by dividing repeat customers by total customers. Measures repeat ordering behavior within the selected period rather than customer retention across periods.

| Property | Value |
|---|---|
| Display folder | 03 - Repeat Purchase |
| Visibility | Visible |
| Model format | `0.00%;-0.00%;0.00%` |
| Direct measure dependencies | `RepeatCustomers`, `TotalCustomers` |
| Explicit column references | None (see expression and measure dependencies) |

```dax
RepeatPurchaseRate =
DIVIDE(
    [RepeatCustomers],
    [TotalCustomers]
)
```

### M05 - Customer Satisfaction

#### `TotalReviews`

Counts the total number of recorded customer review records within the current filter context. Multiple reviews associated with the same order are counted separately.

| Property | Value |
|---|---|
| Display folder | 01 - Review Overview |
| Visibility | Visible |
| Model format | `#,0` |
| Direct measure dependencies | None |
| Explicit column references | None (see expression and measure dependencies) |

```dax
TotalReviews =
COUNTROWS(FactReviews)
```

#### `AverageReviewScore`

Average review score across recorded customer reviews within the current filter context, based on the original rating scale of 1 to 5. Each review record contributes equally to the calculation.

| Property | Value |
|---|---|
| Display folder | 01 - Review Overview |
| Visibility | Visible |
| Model format | `0.00` |
| Direct measure dependencies | None |
| Explicit column references | `FactReviews[review_score]` |

```dax
AverageReviewScore =
AVERAGE(FactReviews[review_score])
```

#### `ReviewCoverageRate`

Percentage of registered orders with at least one recorded customer review, calculated by dividing the distinct number of reviewed orders by the total number of orders.

| Property | Value |
|---|---|
| Display folder | 02 - Review Distribution & Coverage |
| Visibility | Visible |
| Model format | `0.00%;-0.00%;0.00%` |
| Direct measure dependencies | `TotalOrders` |
| Explicit column references | `FactReviews[order_id]` |

```dax
ReviewCoverageRate =
DIVIDE(
    DISTINCTCOUNT(FactReviews[order_id]),
    [TotalOrders]
)
```

#### `PositiveReviewRate`

Percentage of customer review records classified as positive based on review scores of 4 or 5, relative to the total number of recorded reviews within the applicable filter context.

| Property | Value |
|---|---|
| Display folder | 03 - Review Sentiment |
| Visibility | Visible |
| Model format | `0%;-0%;0%` |
| Direct measure dependencies | `TotalReviews` |
| Explicit column references | `FactReviews[review_score]` |

```dax
PositiveReviewRate =
DIVIDE(
    COALESCE(
        CALCULATE(
            [TotalReviews],
            KEEPFILTERS(
                FactReviews[review_score] >= 4
            )
        ),
        0
    ),
    [TotalReviews]
)
```

#### `NegativeReviewRate`

Percentage of customer review records classified as negative based on review scores of 1 or 2, relative to the total number of recorded reviews within the applicable filter context.

| Property | Value |
|---|---|
| Display folder | 03 - Review Sentiment |
| Visibility | Visible |
| Model format | `0%;-0%;0%` |
| Direct measure dependencies | `TotalReviews` |
| Explicit column references | `FactReviews[review_score]` |

```dax
NegativeReviewRate =
DIVIDE(
    COALESCE(
        CALCULATE(
            [TotalReviews],
            KEEPFILTERS(
                FactReviews[review_score] <= 2
            )
        ),
        0
    ),
    [TotalReviews]
)
```

#### `NeutralReviewRate`

Percentage of customer review records classified as neutral based on a review score of 3, relative to the total number of recorded reviews within the applicable filter context.

| Property | Value |
|---|---|
| Display folder | 03 - Review Sentiment |
| Visibility | Visible |
| Model format | `0%;-0%;0%` |
| Direct measure dependencies | `TotalReviews` |
| Explicit column references | `FactReviews[review_score]` |

```dax
NeutralReviewRate =
DIVIDE(
    COALESCE(
        CALCULATE(
            [TotalReviews],
            KEEPFILTERS(
                FactReviews[review_score] = 3
            )
        ),
        0
    ),
    [TotalReviews]
)
```

#### `ReviewScoreShare`

Percentage contribution of each review score to the total number of recorded reviews. Calculated by removing the review score filter from the denominator while preserving other applicable filters.

| Property | Value |
|---|---|
| Display folder | 02 - Review Distribution & Coverage |
| Visibility | Visible |
| Model format | `0.00%;-0.00%;0.00%` |
| Direct measure dependencies | `TotalReviews` |
| Explicit column references | `FactReviews[review_score]` |

```dax
ReviewScoreShare =
DIVIDE(
    [TotalReviews],
    CALCULATE(
        [TotalReviews],
        REMOVEFILTERS(FactReviews[review_score])
    )
)
```

#### `AverageScoreOnTimeOrders`

Average customer review score associated with delivered orders whose actual delivery date is on or before the estimated delivery date. Includes recorded reviews for eligible on-time and early deliveries with valid delivery dates.

| Property | Value |
|---|---|
| Display folder | 04 - Delivery Impact |
| Visibility | Visible |
| Model format | `0.00` |
| Direct measure dependencies | `AverageReviewScore` |
| Explicit column references | `FactOrders[order_status]`, `FactOrders[DeliveryDate]`, `FactOrders[EstimatedDeliveryDate]` |

```dax
AverageScoreOnTimeOrders =
CALCULATE(
    [AverageReviewScore],
    FILTER(
        FactOrders,
        FactOrders[order_status] = "delivered" &&
        NOT ISBLANK(FactOrders[DeliveryDate]) &&
        NOT ISBLANK(FactOrders[EstimatedDeliveryDate]) &&
        FactOrders[DeliveryDate] <=
        FactOrders[EstimatedDeliveryDate]
    )
)
```

#### `AverageScoreDelayedOrders`

Average customer review score associated with delivered orders whose actual delivery date is later than the estimated delivery date. Includes recorded reviews for eligible delayed orders with valid delivery dates.

| Property | Value |
|---|---|
| Display folder | 04 - Delivery Impact |
| Visibility | Visible |
| Model format | `0.00` |
| Direct measure dependencies | `AverageReviewScore` |
| Explicit column references | `FactOrders[order_status]`, `FactOrders[DeliveryDate]`, `FactOrders[EstimatedDeliveryDate]` |

```dax
AverageScoreDelayedOrders =
CALCULATE(
    [AverageReviewScore],
    FILTER(
        FactOrders,
        FactOrders[order_status] = "delivered" &&
        NOT ISBLANK(FactOrders[DeliveryDate]) &&
        NOT ISBLANK(FactOrders[EstimatedDeliveryDate]) &&
        FactOrders[DeliveryDate] >
        FactOrders[EstimatedDeliveryDate]
    )
)
```

#### `SatisfactionGap`

Difference between the average review score of on-time orders and delayed orders, expressed in rating points. Positive values indicate higher average customer ratings for on-time deliveries.

| Property | Value |
|---|---|
| Display folder | 04 - Delivery Impact |
| Visibility | Visible |
| Model format | `0.00` |
| Direct measure dependencies | `AverageScoreOnTimeOrders`, `AverageScoreDelayedOrders` |
| Explicit column references | None (see expression and measure dependencies) |

```dax
SatisfactionGap =
IF(
    NOT ISBLANK([AverageScoreOnTimeOrders]) &&
    NOT ISBLANK([AverageScoreDelayedOrders]),
    [AverageScoreOnTimeOrders] -
    [AverageScoreDelayedOrders]
)
```

### M06 - Time Intelligence

#### `OrdersByApprovalDate`

Counts orders based on their approval date rather than their purchase date by activating the inactive relationship between DimDate[Date] and FactOrders[ApprovalDate]. Excludes orders with missing approval dates and preserves other applicable filters.

| Property | Value |
|---|---|
| Display folder | 04 - Alternative Date Analysis |
| Visibility | Visible |
| Model format | `#,0` |
| Direct measure dependencies | `TotalOrders` |
| Explicit column references | `DimDate[Date]`, `FactOrders[ApprovalDate]` |

```dax
OrdersByApprovalDate =
CALCULATE(
    [TotalOrders],
    USERELATIONSHIP(
        DimDate[Date],
        FactOrders[ApprovalDate]
    ),
    KEEPFILTERS(
        NOT ISBLANK(FactOrders[ApprovalDate])
    )
)
```

#### `OrdersByCarrierDate`

Counts orders using the carrier handover date instead of the purchase date as the date filtering basis. Temporarily activates the relationship between DimDate and FactOrders[CarrierDate].

| Property | Value |
|---|---|
| Display folder | 04 - Alternative Date Analysis |
| Visibility | Visible |
| Model format | `0` |
| Direct measure dependencies | `TotalOrders` |
| Explicit column references | `DimDate[Date]`, `FactOrders[CarrierDate]` |

```dax
OrdersByCarrierDate =
CALCULATE(
    [TotalOrders],
    USERELATIONSHIP(
        DimDate[Date],
        FactOrders[CarrierDate]
    ),
    KEEPFILTERS(
        NOT ISBLANK(FactOrders[CarrierDate])
    )
)
```

#### `OrdersByDeliveryDate`

Counts orders using the recorded customer delivery date instead of the purchase date as the date filtering basis. Temporarily activates the relationship between DimDate and FactOrders[DeliveryDate].

| Property | Value |
|---|---|
| Display folder | 04 - Alternative Date Analysis |
| Visibility | Visible |
| Model format | `#,0` |
| Direct measure dependencies | `TotalOrders` |
| Explicit column references | `DimDate[Date]`, `FactOrders[DeliveryDate]` |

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

#### `OrdersByEstimatedDeliveryDate`

Counts orders using the estimated customer delivery date instead of the purchase date as the date filtering basis. Temporarily activates the relationship between DimDate and FactOrders[EstimatedDeliveryDate].

| Property | Value |
|---|---|
| Display folder | 04 - Alternative Date Analysis |
| Visibility | Visible |
| Model format | `0` |
| Direct measure dependencies | `TotalOrders` |
| Explicit column references | `DimDate[Date]`, `FactOrders[EstimatedDeliveryDate]` |

```dax
OrdersByEstimatedDeliveryDate =
CALCULATE(
    [TotalOrders],
    USERELATIONSHIP(
        DimDate[Date],
        FactOrders[EstimatedDeliveryDate]
    )
)
```

#### `OrdersMoMGrowth`

Percentage change in total orders compared with the corresponding period one month earlier, calculated relative to the previous month's order count.

| Property | Value |
|---|---|
| Display folder | 01 - Period Comparison & Growth |
| Visibility | Visible |
| Model format | `0.00%;-0.00%;0.00%` |
| Direct measure dependencies | `TotalOrders`, `OrdersPreviousMonth` |
| Explicit column references | None (see expression and measure dependencies) |

```dax
OrdersMoMGrowth =
DIVIDE(
    [TotalOrders] - [OrdersPreviousMonth],
    [OrdersPreviousMonth]
)
```

#### `OrdersPreviousMonth`

Total number of orders for the corresponding date period shifted one month backward from the current date filter context.

| Property | Value |
|---|---|
| Display folder | 01 - Period Comparison & Growth |
| Visibility | Visible |
| Model format | `#,0` |
| Direct measure dependencies | `TotalOrders` |
| Explicit column references | `DimDate[Date]` |

```dax
OrdersPreviousMonth =
CALCULATE(
    [TotalOrders],
    DATEADD(DimDate[Date], -1, MONTH)
)
```

#### `SalesMoMGrowth`

Percentage change in total merchandise sales compared with the corresponding period one month earlier, calculated relative to the previous month's sales value.

| Property | Value |
|---|---|
| Display folder | 01 - Period Comparison & Growth |
| Visibility | Visible |
| Model format | `0.00%;-0.00%;0.00%` |
| Direct measure dependencies | `TotalSales`, `SalesPreviousMonth` |
| Explicit column references | None (see expression and measure dependencies) |

```dax
SalesMoMGrowth =
DIVIDE(
    [TotalSales] - [SalesPreviousMonth],
    [SalesPreviousMonth]
)
```

#### `SalesPreviousMonth`

Total merchandise sales for the corresponding date period shifted one month backward from the current date filter context, excluding freight charges.

| Property | Value |
|---|---|
| Display folder | 01 - Period Comparison & Growth |
| Visibility | Visible |
| Model format | `"R$"\ #,0.00;-"R$"\ #,0.00;"R$"\ #,0.00` |
| Direct measure dependencies | `TotalSales` |
| Explicit column references | `DimDate[Date]` |

```dax
SalesPreviousMonth =
CALCULATE(
    [TotalSales],
    DATEADD(DimDate[Date], -1, MONTH)
)
```

#### `SalesPreviousYear`

Total merchandise sales for the corresponding period in the previous year, excluding freight charges and preserving other applicable filters.

| Property | Value |
|---|---|
| Display folder | 01 - Period Comparison & Growth |
| Visibility | Visible |
| Model format | `"R$"\ #,0.00;-"R$"\ #,0.00;"R$"\ #,0.00` |
| Direct measure dependencies | `TotalSales` |
| Explicit column references | `DimDate[Date]` |

```dax
SalesPreviousYear =
CALCULATE(
    [TotalSales],
    SAMEPERIODLASTYEAR(DimDate[Date])
)
```

#### `SalesYoYGrowth`

Percentage change in total merchandise sales compared with the corresponding period in the previous year, calculated relative to the previous year's sales value.

| Property | Value |
|---|---|
| Display folder | 01 - Period Comparison & Growth |
| Visibility | Visible |
| Model format | `0.00%;-0.00%;0.00%` |
| Direct measure dependencies | `TotalSales`, `SalesPreviousYear` |
| Explicit column references | None (see expression and measure dependencies) |

```dax
SalesYoYGrowth =
DIVIDE(
    [TotalSales] - [SalesPreviousYear],
    [SalesPreviousYear]
)
```

#### `OrdersMTD`

Cumulative number of registered orders from the beginning of the calendar month through the latest date in the current date filter context.

| Property | Value |
|---|---|
| Display folder | 02 - Cumulative Performance |
| Visibility | Visible |
| Model format | `#,0` |
| Direct measure dependencies | `TotalOrders` |
| Explicit column references | `DimDate[Date]` |

```dax
OrdersMTD =
TOTALMTD(
    [TotalOrders],
    DimDate[Date]
)
```

#### `OrdersQTD`

Cumulative number of registered orders from the beginning of the calendar quarter through the latest date in the current date filter context.

| Property | Value |
|---|---|
| Display folder | 02 - Cumulative Performance |
| Visibility | Visible |
| Model format | `#,0` |
| Direct measure dependencies | `TotalOrders` |
| Explicit column references | `DimDate[Date]` |

```dax
OrdersQTD =
TOTALQTD(
    [TotalOrders],
    DimDate[Date]
)
```

#### `OrdersYTD`

Cumulative number of registered orders from the beginning of the calendar year through the latest date in the current date filter context.

| Property | Value |
|---|---|
| Display folder | 02 - Cumulative Performance |
| Visibility | Visible |
| Model format | `#,0` |
| Direct measure dependencies | `TotalOrders` |
| Explicit column references | `DimDate[Date]` |

```dax
OrdersYTD =
TOTALYTD(
    [TotalOrders],
    DimDate[Date]
)
```

#### `SalesMTD`

Cumulative merchandise sales from the beginning of the calendar month through the latest date in the current date filter context, excluding freight charges.

| Property | Value |
|---|---|
| Display folder | 02 - Cumulative Performance |
| Visibility | Visible |
| Model format | `"R$"\ #,0.00;-"R$"\ #,0.00;"R$"\ #,0.00` |
| Direct measure dependencies | `TotalSales` |
| Explicit column references | `DimDate[Date]` |

```dax
SalesMTD =
TOTALMTD(
    [TotalSales],
    DimDate[Date]
)
```

#### `SalesQTD`

Cumulative merchandise sales from the beginning of the calendar quarter through the latest date in the current date filter context, excluding freight charges.

| Property | Value |
|---|---|
| Display folder | 02 - Cumulative Performance |
| Visibility | Visible |
| Model format | `"R$"\ #,0.00;-"R$"\ #,0.00;"R$"\ #,0.00` |
| Direct measure dependencies | `TotalSales` |
| Explicit column references | `DimDate[Date]` |

```dax
SalesQTD =
TOTALQTD(
    [TotalSales],
    DimDate[Date]
)
```

#### `SalesYTD`

Cumulative merchandise sales from the beginning of the calendar year through the latest date in the current date filter context, excluding freight charges.

| Property | Value |
|---|---|
| Display folder | 02 - Cumulative Performance |
| Visibility | Visible |
| Model format | `"R$"\ #,0.00;-"R$"\ #,0.00;"R$"\ #,0.00` |
| Direct measure dependencies | `TotalSales` |
| Explicit column references | `DimDate[Date]` |

```dax
SalesYTD =
TOTALYTD(
    [TotalSales],
    DimDate[Date]
)
```

#### `AverageDailySalesRolling30Days`

Average daily merchandise sales over a rolling 30-calendar-day period ending on the latest date in the current date filter context. Calculated by dividing rolling 30-day sales by 30, including days without recorded sales.

| Property | Value |
|---|---|
| Display folder | 03 - Rolling Periods |
| Visibility | Visible |
| Model format | `"R$"\ #,0.00;-"R$"\ #,0.00;"R$"\ #,0.00` |
| Direct measure dependencies | `SalesRolling30Days` |
| Explicit column references | None (see expression and measure dependencies) |

```dax
AverageDailySalesRolling30Days =
DIVIDE(
    [SalesRolling30Days],
    30
)
```

#### `SalesRolling30Days`

Total merchandise sales over a rolling 30-calendar-day period ending on the latest date in the current date filter context, excluding freight charges.

| Property | Value |
|---|---|
| Display folder | 03 - Rolling Periods |
| Visibility | Visible |
| Model format | `"R$"\ #,0.00;-"R$"\ #,0.00;"R$"\ #,0.00` |
| Direct measure dependencies | `TotalSales` |
| Explicit column references | `DimDate[Date]` |

```dax
SalesRolling30Days =
CALCULATE(
    [TotalSales],
    DATESINPERIOD(
        DimDate[Date],
        MAX(DimDate[Date]),
        -30,
        DAY
    )
)
```

#### `SalesRolling90Days`

Total merchandise sales over a rolling 90-calendar-day period ending on the latest date in the current date filter context, excluding freight charges.

| Property | Value |
|---|---|
| Display folder | 03 - Rolling Periods |
| Visibility | Visible |
| Model format | `"R$"\ #,0.00;-"R$"\ #,0.00;"R$"\ #,0.00` |
| Direct measure dependencies | `TotalSales` |
| Explicit column references | `DimDate[Date]` |

```dax
SalesRolling90Days =
CALCULATE(
    [TotalSales],
    DATESINPERIOD(
        DimDate[Date],
        MAX(DimDate[Date]),
        -90,
        DAY
    )
)
```

### M07 - KPI Validation

#### `OrdersWithItems`

Counts distinct order IDs represented in the order items fact table within the current filter context. Used to assess order item coverage and support data completeness validation.

| Property | Value |
|---|---|
| Display folder | 01 - Order Items Coverage |
| Visibility | Hidden |
| Model format | `#,0` |
| Direct measure dependencies | None |
| Explicit column references | `FactOrderItems[order_id]` |

```dax
OrdersWithItems =
DISTINCTCOUNT(FactOrderItems[order_id])
```

#### `OrdersWithoutItems`

Counts registered orders without associated order items within the applicable filter context. Used to identify gaps in order item coverage and support data completeness assessment.

| Property | Value |
|---|---|
| Display folder | 01 - Order Items Coverage |
| Visibility | Hidden |
| Model format | `#,0` |
| Direct measure dependencies | `TotalOrders`, `OrdersWithItems` |
| Explicit column references | None (see expression and measure dependencies) |

```dax
OrdersWithoutItems =
[TotalOrders] - [OrdersWithItems]
```

#### `OrdersWithPayments`

Counts distinct registered orders associated with at least one payment record within the applicable filter context, regardless of payment method or the number of payment transactions.

| Property | Value |
|---|---|
| Display folder | 02 - Payment Coverage |
| Visibility | Hidden |
| Model format | `#,0` |
| Direct measure dependencies | None |
| Explicit column references | `FactPayments[order_id]` |

```dax
OrdersWithPayments =
DISTINCTCOUNT(FactPayments[order_id])
```

#### `OrdersWithoutPayments`

Counts registered orders without associated payment records within the applicable filter context. Used to assess payment data completeness and identify orders lacking recorded payment information.

| Property | Value |
|---|---|
| Display folder | 02 - Payment Coverage |
| Visibility | Hidden |
| Model format | `#,0` |
| Direct measure dependencies | `TotalOrders`, `OrdersWithPayments` |
| Explicit column references | None (see expression and measure dependencies) |

```dax
OrdersWithoutPayments =
[TotalOrders] - [OrdersWithPayments]
```

#### `OrdersWithReviews`

Counts distinct registered orders associated with at least one customer review record within the applicable filter context, regardless of review score or the number of reviews associated with each order.

| Property | Value |
|---|---|
| Display folder | 03 - Review Coverage |
| Visibility | Hidden |
| Model format | `#,0` |
| Direct measure dependencies | None |
| Explicit column references | `FactReviews[order_id]` |

```dax
OrdersWithReviews =
DISTINCTCOUNT(FactReviews[order_id])
```

#### `OrdersWithoutReviews`

Counts registered orders without associated customer review records within the applicable filter context. Used to assess review coverage and identify orders without recorded customer feedback.

| Property | Value |
|---|---|
| Display folder | 03 - Review Coverage |
| Visibility | Hidden |
| Model format | `#,0` |
| Direct measure dependencies | `TotalOrders`, `OrdersWithReviews` |
| Explicit column references | None (see expression and measure dependencies) |

```dax
OrdersWithoutReviews =
[TotalOrders] - [OrdersWithReviews]
```

## 5. Selected regression references

These values come from the recorded Power BI validation runs in the unrestricted report context unless noted otherwise. I show practical precision here; the queries retain their own reference values and tolerances.

| Measure | Reference value | Validation suite |
|---|---:|---|
| `TotalSales` | 13,591,643.70 BRL | V02, V05, V15 |
| `TotalFreight` | 2,251,909.54 BRL | V02, V05, V15 |
| `TotalPayments` | 16,008,872.12 BRL | V02, V05, V15 |
| `PaymentDiscrepancy` | 165,318.88 BRL | V05, V15 |
| `PaymentDiscrepancyPct` | 1.0434457315% | V05 |
| `AverageOrderValue` | 136.6805 BRL | V05 |
| `DeliveredSales` | 13,221,498.11 BRL | V05 |
| `DeliveredAOV` | 137.0416 BRL | V05 |
| `TotalOrders` | 99,441 | V02, V15 |
| `TotalItemsOrdered` | 112,650 | V02, V15 |
| `DeliveredOrders` | 96,478 | V15 |
| `OnTimeOrders` | 89,936 | V15 |
| `DelayedOrders` | 6,534 | V15 |
| `AverageDeliveryDays` | 12.558217098052 | V15 |
| `MedianDeliveryDays` | 10.217476851853 | V15 |
| `P90DeliveryDays` | 23.096377314814 | V15 |
| `AverageShippingDistanceKm` | 596.619524676118 | V15 |
| `InterstateOrderRate` | 64.1690146555% | V15 |
| `TotalCustomers` | 96,096 | V02, V15 |
| `RepeatCustomers` | 2,997 | V15 |
| `TotalReviews` | 99,224 | V02, V15 |
| `AverageReviewScore` | 4.086420624043 | V02, V15 |
| `SatisfactionGap` | 2.018955311345 points | V15 |
| `OrdersWithoutItems` | 775 | V05 |
| `OrdersWithoutPayments` | 1 | V05 |
| `OrdersWithoutReviews` | 768 | Previously confirmed P08 baseline |
| `TrendSales` (May 2018) | 996,517.68 BRL | V18 |
| `TrendAOV` (May 2018) | 144.9902 BRL | V18 |
| `TrendSalesYoYGrowth` (May 2018) | 96.9125684583% | V18 |

V06 covers time intelligence and alternative date relationships. V17 and V18 cover source eligibility, partial months, baseline trends and selected state/status filters. V19 checks measure metadata and visibility. See the validation queries and results for individual test definitions and expected exceptions.

## 6. Maintenance and verification

- Preserve the measure names and business definitions when changing visual labels.
- Before changing a formula, assess its direct and indirect dependencies and its behavior under relevant filters, including empty contexts.
- Compare changes against the existing validation queries; do not adjust reference values solely to make a test pass.
- Record deliberate changes to the calculation population, denominator or filter scope as analytical decisions, even when the numerical effect is small.
- Maintain separate unrestricted and coverage-qualified trend measures where their analytical purposes differ.

### Catalog extraction checks

| Check | Result |
|---|---|
| Unique measure definitions | 91/91 |
| Nonempty stored descriptions | 91/91 |
| Display folders present | 91/91 |
| Format strings present | 91/91 |
| Visibility | 84 visible, 7 hidden |
| Explicit column references resolved against saved TMDL | All resolved |
| Cycles in extracted direct measure references | None detected |

These checks cover the saved definitions, not DAX execution. For results from actual model execution and the known exceptions, see [Validation](validation.md).

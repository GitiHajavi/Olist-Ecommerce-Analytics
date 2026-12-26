# Report Visual Interactions

[Back to project overview](../README.md) · [Semantic model](semantic-model.md) · [Validation](validation.md)

## 1. Why I control interactions

When I select a chart, I expect the rest of the report to respond in a way that makes business sense. Not every selection should filter every KPI. Selecting a payment method, for example, does not establish which merchandise sales belong to that payment method.

I use Filter when I want to analyze a smaller population, Highlight when I want to compare it with the wider population, and None when an interaction would distort the result or remove a useful benchmark.

## 2. Reading the matrices

The tables reflect the explicit interaction settings in the published Power BI template, including the final visual refinements. D means that there was no explicit entry in the file, rather than a verified Filter, Highlight or None. The tables are a configuration reference, not a claim that every possible selection has been tested in the final PBIX.

| Symbol | Meaning |
|---|---|
| F | Explicit DataFilter (Filter) |
| H | Explicit HighlightFilter (Highlight) |
| N | Explicit NoFilter (None) |
| D | No explicit interaction entry in the saved configuration; default behavior not independently verified |
| — | Self-interaction; not applicable |

Read across a row to see what happens when you select a slicer or chart. S = slicer, K = KPI card and V = analytical visual. The IDs are local to each page. Decorative objects and outgoing card entries are omitted from the matrices but retained in the configuration inventory.

The actual response also depends on the field being selected, the DAX, the filter path and the visual type. Where the file contains a default (D), check Edit interactions and test a selection before treating it as confirmed.

### Saved interaction inventory

| Page | Slicers | Cards | Charts / tables | Filter | Highlight | None | Total explicit entries |
|---|---:|---:|---:|---:|---:|---:|---:|
| P01 — Executive Overview | 2 | 5 | 4 | 14 | 0 | 66 | 80 |
| P02 — Sales & Revenue | 3 | 5 | 4 | 10 | 0 | 21 | 31 |
| P03 — Product & Seller Performance | 3 | 5 | 4 | 11 | 3 | 18 | 32 |
| P04 — Logistics & Delivery | 2 | 5 | 4 | 6 | 1 | 15 | 22 |
| P05 — Customer Behavior | 2 | 5 | 4 | 4 | 3 | 10 | 17 |
| P06 — Customer Satisfaction | 3 | 5 | 4 | 2 | 3 | 33 | 38 |
| P07 — Geographic Analysis | 2 | 5 | 4 | 8 | 9 | 9 | 26 |
| P08 — Data Quality & Reliability | 1 | 5 | 4 | 7 | 2 | 20 | 29 |
| **Total** | **18** | **40** | **32** | **62** | **21** | **192** | **275** |

These counts describe the published template. Its 275 explicit entries resolve to valid visual IDs, with no duplicated source–target pairs. Four entries on P08 target a text box, and P01 also has outgoing card entries. There are 90 analytical visuals and slicers.

## 3. Page-Level Interaction Matrices

### P01 — Executive Overview

| ID | Visual |
|---|---|
| S1 | Purchase Date |
| S2 | Customer State |
| K1 | Gross Sales (BRL) |
| K2 | Total Orders |
| K3 | Unique Customers |
| K4 | Avg. Order Value |
| K5 | Order Delivery Rate (%) |
| V1 | Monthly Sales Trend |
| V2 | Order Status Distribution |
| V3 | Top 5 Product Categories by Sales |
| V4 | Review Score Distribution |

| Source / Target | S1 | S2 | K1 | K2 | K3 | K4 | K5 | V1 | V2 | V3 | V4 |
|---| :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| S1 | — | N | F | D | D | D | D | D | D | D | D |
| S2 | D | — | D | D | D | D | D | D | D | D | D |
| V1 | D | N | F | F | F | F | F | — | F | F | F |
| V2 | D | N | D | F | F | D | N | F | — | F | F |
| V3 | D | N | D | N | N | N | N | N | N | — | N |
| V4 | D | N | N | N | N | N | N | N | N | N | — |

I designed this page to give a consistent management overview. Purchase Date and Customer State define the overall scope; selecting a month can narrow that scope. I leave Order Delivery Rate independent of an order-status chart selection, so selecting delivered does not turn it into a trivial 100%. Category selections can change merchandise sales, but not automatically the order count or customer population. I disabled the category-to-trend interaction because that chart also contains order-level AOV and order-count tooltips. The review distribution receives filters but does not send them to other analytical visuals.

### P02 — Sales & Revenue

| ID | Visual |
|---|---|
| S1 | Purchase Date |
| S2 | Customer State |
| S3 | Order Status |
| K1 | Gross Sales (BRL) |
| K2 | Delivered Sales (BRL) |
| K3 | Total Payments (BRL) |
| K4 | Avg. Order Value (BRL) |
| K5 | Total Freight (BRL) |
| V1 | Monthly Sales & YoY Growth |
| V2 | Payment Value by Payment Method |
| V3 | Monthly Average Order Value |
| V4 | Sales by Order Status |

| Source / Target | S1 | S2 | S3 | K1 | K2 | K3 | K4 | K5 | V1 | V2 | V3 | V4 |
|---| :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| S1 | — | N | N | D | D | D | D | D | D | D | D | D |
| S2 | D | — | N | F | F | F | D | D | D | D | D | D |
| S3 | D | N | — | D | D | D | D | D | D | D | D | D |
| V1 | D | N | N | D | D | D | D | D | — | F | N | F |
| V2 | D | N | N | N | N | F | N | N | N | — | N | N |
| V3 | D | N | N | D | D | D | D | D | N | F | — | F |
| V4 | D | N | N | D | D | D | D | D | F | F | D | — |

I use date, state and order status to define the analysis scope. I keep V1 and V3 independent of each other so a month selection does not collapse the other time series. Payment Method filters Total Payments only: multiple payment methods can belong to one order, and FactPayments does not back-filter merchandise or order counts. The detailed sales trend omits the general MoM and prior-year sales tooltips because they do not enforce complete-month eligibility. YoY retrieves the comparable prior-year month while retaining non-date filters. DeliveredSales uses `KEEPFILTERS` on delivered status, so non-delivered selections must not be interpreted as delivered merchandise sales.

### P03 — Product & Seller Performance

| ID | Visual |
|---|---|
| S1 | Product Category |
| S2 | Seller State |
| S3 | Seller ID |
| K1 | Gross Sales (BRL) |
| K2 | Items Ordered |
| K3 | Unique Products Ordered |
| K4 | Active Sellers |
| K5 | Avg. Sales per Seller (BRL) |
| V1 | Top 10 Product Categories by Sales |
| V2 | Top 10 Product Categories by Items Ordered |
| V3 | Top 10 Sellers by Sales |
| V4 | Seller Sales vs. Items Ordered |

| Source / Target | S1 | S2 | S3 | K1 | K2 | K3 | K4 | K5 | V1 | V2 | V3 | V4 |
|---| :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| S1 | — | N | N | D | D | D | D | D | F | F | D | D |
| S2 | N | — | F | D | D | D | D | D | D | D | D | D |
| S3 | N | N | — | D | D | D | D | D | D | D | F | F |
| V1 | N | N | N | D | D | D | D | D | — | H | F | D |
| V2 | N | N | N | D | D | D | D | D | H | — | F | D |
| V3 | N | N | N | D | D | D | D | D | F | F | — | N |
| V4 | N | N | N | D | D | D | D | D | F | F | H | — |

This is the page where product and seller selections make the most sense. All five KPI measures depend on item-level data, so the selections can filter a coherent population. I set Seller State to narrow the Seller ID list without making the reverse selection restrict the state list. The two category charts highlight each other to preserve the comparison. A seller selected from V3 filters the category charts but leaves the scatter plot intact; the scatter plot can highlight the selected seller in V3 if that seller is in the Top 10. Unspecified modes remain marked D.

### P04 — Logistics & Delivery

| ID | Visual |
|---|---|
| S1 | Purchase Date |
| S2 | Customer State |
| K1 | Order Delivery Rate (%) |
| K2 | On-Time Delivery Rate (%) |
| K3 | Late Delivery Rate (%) |
| K4 | Avg. Delivery Time (Days) |
| K5 | Avg. Delay Duration (Days) |
| V1 | Monthly Delivery Time Trend |
| V2 | Average Fulfillment Time by Stage (Days) |
| V3 | Monthly On-Time vs. Delayed Order Share |
| V4 | Top 10 States by Average Freight per Order |

| Source / Target | S1 | S2 | K1 | K2 | K3 | K4 | K5 | V1 | V2 | V3 | V4 |
|---| :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| S1 | — | N | D | D | D | D | D | D | D | D | D |
| S2 | D | — | D | D | D | D | D | D | D | D | N |
| V1 | D | N | D | D | D | D | D | — | F | H | F |
| V2 | D | N | N | N | N | N | N | N | — | N | N |
| V3 | D | N | D | D | D | D | D | N | F | — | F |
| V4 | D | N | D | D | D | D | D | D | F | F | — |

I use date and state to scope the logistics metrics. The monthly delivery trend highlights the on-time/delayed chart, while the reverse interaction leaves the line trend intact. Fulfillment stages are separate duration measures rather than row categories, so V2 does not filter other charts. The same distinction applies to on-time and delayed segments in V3: a selection may transmit the month, not an order-level punctuality flag. I keep the freight ranking independent of the state slicer to retain the cross-state benchmark; the date slicer still defines the intended time scope. Its subtitle is `Independent of Customer State Slicer`.

### P05 — Customer Behavior

| ID | Visual |
|---|---|
| S1 | Purchase Date |
| S2 | Customer State |
| K1 | Unique Customers |
| K2 | Repeat Customers |
| K3 | Repeat Purchase Rate (%) |
| K4 | Avg. Orders per Customer |
| K5 | Avg. Sales per Customer (BRL) |
| V1 | New vs. Returning Customers by Month |
| V2 | Monthly Repeat Purchase Rate |
| V3 | Monthly Average Sales per Customer |
| V4 | Top 10 States by Customer Count |

| Source / Target | S1 | S2 | K1 | K2 | K3 | K4 | K5 | V1 | V2 | V3 | V4 |
|---| :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| S1 | — | N | D | D | D | D | D | D | D | D | F |
| S2 | D | — | D | D | D | D | D | D | D | D | N |
| V1 | D | N | D | D | D | D | D | — | N | N | F |
| V2 | D | N | D | D | D | D | D | H | — | N | F |
| V3 | D | N | D | D | D | D | D | H | N | — | F |
| V4 | D | N | D | D | D | D | D | H | D | D | — |

I want to be able to select a month or state without losing the other monthly trends. V2 and V3 highlight the customer-acquisition chart; month selections filter the state ranking. V4 highlights V1 and is intended to filter the two line charts. I keep the state ranking itself independent of the Customer State slicer, so there is still a comparative reference. Its subtitle is `Independent of Customer State Slicer`. New and Returning Customers are separate measures, not a row-level category filter.

### P06 — Customer Satisfaction

| ID | Visual |
|---|---|
| S1 | Purchase Date |
| S2 | Customer State |
| S3 | Review Score |
| K1 | Avg. Review Score |
| K2 | Total Reviews |
| K3 | Positive Review Rate (%) |
| K4 | Negative Review Rate (%) |
| K5 | Review Coverage Rate (%) |
| V1 | Average Review Score by Month |
| V2 | Review Score Distribution |
| V3 | Monthly Review Rating Mix |
| V4 | Average Review Score: On-Time vs. Delayed Orders |

| Source / Target | S1 | S2 | S3 | K1 | K2 | K3 | K4 | K5 | V1 | V2 | V3 | V4 |
|---| :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| S1 | — | N | N | D | D | D | D | D | D | D | D | D |
| S2 | D | — | N | D | D | D | D | D | D | D | D | D |
| S3 | D | N | — | N | D | N | N | N | N | N | N | N |
| V1 | D | N | D | D | D | D | D | D | — | H | H | F |
| V2 | D | N | N | N | D | N | N | N | N | — | N | N |
| V3 | D | N | D | D | D | D | D | D | N | H | — | F |
| V4 | D | N | D | N | N | N | N | N | N | N | N | — |

I restrict Review Score and selections in the distribution chart to Total Reviews. If I select score 5, I want to see the number of five-star reviews without turning the average into 5 and the positive rate into 100%. Date and state still define the common context. The monthly trend highlights the distribution and rating mix, and filters the delivery-related comparison. The rating-mix chart highlights the distribution and filters the delivery comparison without collapsing the line trend. The final comparison consists of two measures, not a row-level delivery-status category, so it does not filter other charts. The score slicer carries a label explaining its limited scope.

### P07 — Geographic Analysis

| ID | Visual |
|---|---|
| S1 | Purchase Date |
| S2 | Customer State |
| K1 | Gross Sales (BRL) |
| K2 | Unique Customers |
| K3 | Avg. Shipping Distance (km) |
| K4 | Interstate Order Rate (%) |
| K5 | Avg. Freight per Order (BRL) |
| V1 | Sales by Customer State |
| V2 | Top 5 States by Sales |
| V3 | Top 5 States by Average Shipping Distance |
| V4 | Top 20 States by Interstate Order Rate |

| Source / Target | S1 | S2 | K1 | K2 | K3 | K4 | K5 | V1 | V2 | V3 | V4 |
|---| :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| S1 | — | N | D | D | D | D | D | D | D | D | D |
| S2 | D | — | D | D | D | D | D | N | N | N | N |
| V1 | D | N | F | F | F | F | F | — | H | H | H |
| V2 | D | N | D | D | D | D | D | F | — | H | H |
| V3 | D | N | D | D | D | D | D | F | H | — | H |
| V4 | D | N | D | D | D | D | D | F | H | H | — |

I keep state comparisons visible while exploring individual states. Purchase Date filters the page; Customer State filters the five cards only. Selecting a map bubble can filter the cards and highlight the rankings. I use Filter from the rankings to the map because Highlight is unavailable for that target. The bubbles use average available customer coordinates by state, not official state centroids. A chart selection conflicting with the state slicer can leave the cards blank; that case has not been independently retested. The map recovered from an initial loading failure, whose cause remains unknown.

### P08 — Data Quality & Reliability

| ID | Visual |
|---|---|
| S1 | Order Status |
| K1 | Total Orders |
| K2 | Orders Without Items |
| K3 | Orders Without Payments |
| K4 | Orders Without Reviews |
| K5 | Net Payment Discrepancy |
| V1 | Orders with Item, Payment & Review Records |
| V2 | Missing Order Records by Order Status |
| V3 | Monthly Net Payment Discrepancy |
| V4 | Data Quality Summary by Order Status |

| Source / Target | S1 | K1 | K2 | K3 | K4 | K5 | V1 | V2 | V3 | V4 |
|---| :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| S1 | — | F | D | D | D | D | N | D | D | D |
| V1 | N | N | N | N | N | N | — | N | N | N |
| V2 | N | F | D | D | D | D | N | — | F | D |
| V3 | N | F | D | D | D | D | N | H | — | F |
| V4 | N | F | D | D | D | D | N | H | F | — |

I keep V1 as a fixed full-dataset completeness reference, independent of the local slicer and chart selections. Its subtitle makes the scope explicit; the visual does not override report/page filters, security or a data refresh. The monthly discrepancy chart uses Filter rather than Highlight when selecting an order status. Net financial differences can be positive or negative, so a subset’s net discrepancy can exceed the overall net total. Highlight is useful for the missing-record counts in V2, where comparing a selected month or status with the wider population makes sense. Selecting a series from the independent missing-record measures does not automatically transmit a missing-record flag.

## 4. Semantic Model Constraints

| Selection field | Filter path / boundary | Design implication |
|---|---|---|
| DimDate[Date] | Active purchase-date relationship to FactOrders; then to child facts | Purchase-period selections can scope all related facts; event-date measures may activate other date relationships. |
| DimCustomers[customer_state] | DimCustomers → FactOrders → child facts | Geographic selections can scope order, sales, payment and review measures. |
| FactOrders[order_status] | FactOrders → FactOrderItems, FactPayments, FactReviews | Status selections can scope downstream facts, but rate denominators must remain meaningful. |
| DimProducts / DimSellers | Filter FactOrderItems; no reverse propagation to FactOrders | Do not infer order-level or customer-level populations from product/seller selections without explicit DAX. |
| FactPayments[payment_type] | Filter FactPayments; no reverse propagation to FactOrders | Restrict payment-method interactions to valid payment measures. |
| FactReviews[review_score] | Filter FactReviews; no reverse propagation to FactOrders | Avoid changing order-level indicators or creating misleading rating-conditioned ratios. |

The relationship model remains single-directional. I did not introduce bidirectional relationships simply to make all visuals respond to selection. For model structure and measure definitions, see [Semantic Model](semantic-model.md) and [DAX Measures](dax-measures.md).

## 5. Slicer Synchronization and Local Scope

Slicer synchronization across pages is distinct from local Edit interactions. The saved visual definitions identify the following sync groups:

| Group | Field | Visible group members in snapshot |
|---|---|---|
| Date | DimDate[Date] | P01, P02, P04, P05, P06, P07 |
| customer_state1 | DimCustomers[customer_state] | P01, P02, P04, P05, P06, P07 |
| customer_state | DimProducts[product_category_name_english] | P03 only |
| seller_state | DimSellers[seller_state] | P03 only |
| order_status | FactOrders[order_status] | P02 only |

The saved groups specify `fieldChanges = true` and `filterChanges = true`. Seller ID on P03, Review Score on P06 and Order Status on P08 have no sync group in the visual definitions. The Product Category group has an internal name of `customer_state`, but it is a singleton group, not a geographic synchronization rule. Group metadata is not proof of the behavior of every hidden or synchronized instance. When navigating between pages, check the shared selections, particularly where the state slicer has a restricted local scope.

## 6. Runtime Verification and Regression Checklist

I use the following scenarios to distinguish recorded functional checks from cases that still need a live test after the final visual refinements.

| Page / scenario | Expected behavior | Evidence status |
|---|---|---|
| P01 — category selection | Gross Sales changes; order-level cards and monthly sales trend do not respond to the selection | Final design recorded; runtime retest not recorded |
| P02 — complete and partial date ranges, state/status combinations | Trend charts suppress incomplete months; general KPIs retain the selected data scope | Previously tested; V17/V18 and selected visual scenarios |
| P02 — payment method selection | Total Payments responds; sales and AOV do not acquire a payment-method scope | Final design recorded; runtime retest not recorded |
| P03 — Seller State selection | Seller ID list is restricted to the state; other item-grain indicators respond | Explicit cascade configuration; verify in the refreshed report |
| P04 — monthly selection and state ranking | Monthly context propagates where intended; V1 → V3 highlights; ranking V4 ignores Customer State | Saved settings and documented final design; runtime retest not recorded |
| P05 — state and month | Trend measures respond to state/month context as designed; state slicer leaves V4 comparison intact | Saved settings and documented final design; runtime retest not recorded |
| P06 — review score 5, full default period | Total Reviews becomes 57,328; other KPIs and charts retain the common date/state context | Expected scenario; verify after final interaction adjustments |
| P07 — Customer State SP | Five cards change; map and three rankings retain comparative context | Functional test completed |
| P07 — Purchase Date Jan–Jun 2018 | Cards, map bubble sizes and rankings update | Functional test completed (4/4 checks passed) |
| P07 — map tooltip SP | State and coordinates are plausible; sales R$ 5,202,955.05 agrees with rounded sales chart | Previously inspected sample, not an independent all-state reconciliation |
| P07 — conflicting state selections | Check for blank cards when slicer and chart selections have no common state | Recommended targeted test |
| P08 — month or status selection | V1 stays fixed; other visuals respond according to matrix; signed net discrepancy is filtered | Final design recorded; runtime retest not recorded |

To check an interaction, select its source in Format → Edit interactions, compare the target icons with the matrix, and test a representative selection. Check both the KPI and tooltip values, then clear the selection and restore the default slicers. If the underlying measure changes, use the [DAX regression queries](validation.md) as well.

## 7. Practical limits

I did not use bidirectional relationships to make every click work. The design should protect the business meaning of each measure even if that means disabling a convenient interaction.

- The saved configuration records explicit modes; D entries are unresolved defaults, not verified interaction modes. The final changes are reflected in the template configuration.
- The interaction review includes selected runtime scenarios, not every cross-visual and cross-page combination.
- Highlight preserves comparison context when the visual supports it, but a selection outside a Top N might not be visible.
- A series made from separate measures does not necessarily create a categorical row filter.
- I save the report with default slicers and no selected data points. Map rendering depends on connectivity and local settings; the earlier loading failure recovered without a confirmed cause.

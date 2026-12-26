# Known Limitations

[Back to project overview](../README.md) · [Business insights](business-insights.md) · [Validation](validation.md)

I built this report to answer business questions using the available Olist records, not to reconstruct the entire business. There are several places where a calculation is correct but the conclusion a reader draws from it may go too far. I have kept those boundaries explicit so that the report can be used without overstating what the data supports.

## 1. Historical coverage and seasonality

The first recorded purchase is on 4 September 2016 and the last is on 17 October 2018. The date dimension covers the full calendar years 2016–2018, but the presence of a date in the calendar does not mean transactions were recorded on that day.

The beginning and end of the dataset are particularly sparse. For the detailed Sales & Revenue trends, I required at least one recorded order item on every calendar day of a month and the inclusion of the entire month in the selected date range. This leaves 18 eligible months (February 2017–July 2018), with six comparable year-over-year months (February–July 2018).

This rule is a practical coverage check, not evidence that every transaction was captured. It is evaluated globally, not separately for each state or order status. The executive overview and other monthly charts can still display sparse periods; the general time-intelligence measures do not impose the same eligibility rule. I would not use the apparent sales decline at the end of the dataset to infer a decline in the business, or use the limited number of comparable periods to establish a long-term seasonal pattern.

## 2. Financial interpretation

Merchandise sales, freight charges and payments are three different quantities. The report does not contain the full accounting records needed to calculate Olist's recognized revenue, contribution margin, net profit or cash flow.

| Observation | Interpretation boundary |
|---|---|
| R$ 13,591,643.70 in merchandise sales | Sum of recorded item prices across all order statuses, excluding freight; not recognized platform revenue. |
| R$ 13,221,498.11 in delivered merchandise sales | Merchandise value associated with delivered orders; not proof of settled or nonrefundable revenue. |
| R$ 165,318.88 net payment discrepancy | Recorded payments less merchandise sales and freight; not a confirmed loss or accounting error. |
| R$ 166,007.36 absolute discrepancy | Sum of absolute order-level differences, which avoids cancellation between positive and negative balances. |
| 1,076 orders outside the R$ 0.01 reconciliation tolerance | Orders requiring further investigation, not evidence of fraud. |

I retained the 775 orders without items and the single order without a payment record. General average order value uses all orders in context, including orders without item records. Average freight per order, by contrast, uses orders represented in the item table. The two denominators should not be assumed to be identical.

To explain the discrepancies or assess profitability, I would need settlement, refund, cancellation, fee and cost records. A payment-method breakdown describes recorded payment value; orders can use multiple methods, so it is not automatically a breakdown of merchandise sales or distinct orders.

## 3. Logistics measurements

I distinguish the status of an order from whether enough information exists to calculate its delivery performance. Of 96,478 delivered orders, eight have no actual delivery timestamp. They count as delivered but are excluded from calculations requiring that timestamp. The validated average, median and P90 delivery duration population contains 96,470 orders.

Negative intervals also occur in the source: 166 dispatch pairs, 1,359 processing pairs and 23 shipping pairs. I exclude these intervals from the relevant duration measures rather than remove the underlying orders. The counts can overlap and should not be added to obtain a distinct affected-order count.

A few measurement details matter when interpreting the logistics page:

- Dispatch measures purchase to carrier handoff; processing measures approval to carrier handoff. These intervals overlap, and stage averages have different eligible populations. Adding them does not reconstruct total delivery time.
- Delivery duration uses elapsed time, while on-time classification and average delay compare calendar dates. The latter cannot establish punctuality at the hour or minute level.
- The source audit found no negative approval intervals and no missing purchase timestamps. The saved approval measures do not explicitly guard against both exceptions, and dispatch relies on purchase-timestamp completeness. If a new source version is used, I would recheck these assumptions before reusing the results.

The report does not include actual carrier routes or a complete event history. I would use its duration distributions to locate potential bottlenecks, then investigate the process with more detailed operational records.

## 4. Customer behavior and satisfaction

I identify distinct customers using `customer_unique_id`. The 3.12% repeat purchase rate describes repeat ordering within the observed data, not lifetime retention. A customer acquired near the end of the observation window has less opportunity to return. A first observed purchase is not necessarily the customer's first-ever purchase.

The new-customer calculation removes the date-dimension filter when looking for the first observed purchase, while other applicable filters remain. Consequently, classifications can change with the analytical context; distinct customer totals are not additive across months or states. A fixed-follow-up cohort analysis would be a better basis for evaluating retention over time.

Reviews have their own grain. There are 99,224 review records but 768 orders with no review record. Some orders have multiple reviews, and an absent written comment does not mean the numeric rating is missing. Average ratings and sentiment shares describe review records; review coverage describes distinct reviewed orders. They are not interchangeable.

The observed satisfaction gap between on-time and late deliveries is approximately 2.02 rating points. I consider this a useful signal for further investigation, not proof that delivery delay alone caused the difference. Product category, seller, location and other unobserved factors may also influence reviews. I would compare similar order groups and assess response coverage before proposing a causal intervention.

## 5. Geographic estimates

The location data is based on postal-code prefixes. I cleaned and aggregated the geolocation lookup, then joined it to customer and seller records without removing unmatched rows. After enrichment, 279 customer records and seven seller records have no matching coordinates. Those counts refer to dimension records, not necessarily distinct people or affected shipments.

The average shipping distance of 596.62 km is an item-weighted Haversine estimate using available customer and seller coordinates. Missing coordinate pairs are excluded. It is not an average road distance, a verified shipment route or an order-weighted measure. State-level map bubbles use average available customer coordinates rather than official state centroids.

The interstate order rate counts orders with at least one cross-state item relative to orders with at least one item with known customer and seller states. It should not be interpreted as the percentage of individual parcels crossing state borders. A multi-seller order may include both local and interstate items.

These measures are suitable for broad geographic comparisons. For route optimization or freight costing, I would need shipment-level locations, carrier routes, parcel characteristics and actual transport charges.

## 6. Model and report behavior

I kept single-direction relationships so that the meaning of a filter remains predictable. Product and seller selections reach the item fact table but do not automatically propagate back to the order table. Likewise, payment methods and review scores do not automatically filter the entire order population. A ratio can therefore be misleading if its numerator and denominator respond to different filters.

I address this in the report by limiting interactions that do not have a valid analytical interpretation. Some charts intentionally remain comparison references, while certain slicers affect only selected KPI cards. These choices are explained in the [visual interaction documentation](visual-interactions.md).

Two further considerations apply when exploring the report: selecting a series built from separate measures does not necessarily pass a categorical row filter, and highlighting an entity outside a displayed Top N may produce no visible highlight. A blank value can also mean that no eligible records exist under the current selection; it is not automatically zero.

## 7. Validation and deployment boundaries

The recorded final numerical regression includes 299 passed checks, 17 informational or diagnostic results and no failures. These include repeated controls and composite checks. They support the tested calculations, not a claim that every possible filter combination has been verified.

I inspected all eight report pages and tested representative interactions. The map initially failed to load and later recovered; I did not establish the cause. Map rendering may depend on connectivity and local Power BI settings. Final presentation and interaction refinements did not change the underlying DAX, but not every final interaction was independently rerun. I recorded 50 DAX Studio executions across five workloads. These local query timings do not establish visual rendering time, refresh speed, service performance or scalability beyond this dataset. See the [performance benchmark](performance-benchmark.md).

For reproducibility, the local source folder must be configured before refreshing the report. Matching source row counts alone does not establish identical source contents. A different dataset version, date range or model relationship configuration warrants revalidation rather than assuming the existing baselines still apply.

## What I would extend next

| Additional evidence or work | Question it would help answer |
|---|---|
| Complete transaction periods and fixed-window customer cohorts | Is observed growth sustained, and how does repeat purchase behavior change over comparable follow-up periods? |
| Settlement, refund and cost data | What explains financial discrepancies, and which segments generate actual margin? |
| Detailed carrier events and shipment records | Where do delays arise, and what drives actual shipping cost? |
| Comparable customer and order segments, with response coverage checks | Does the relationship between delivery performance and satisfaction persist after accounting for other factors? |
| Repeatable interaction tests and measured query timings | How reliably and efficiently does the report behave after a model change or with larger data volumes? |

These are extensions I would consider if the project were used for ongoing operational decisions. They are not analyses or production capabilities I claim to have completed.

Related technical details: [Dataset](dataset.md), [Data cleaning](data-cleaning.md), [Semantic model](semantic-model.md), [DAX measures](dax-measures.md).

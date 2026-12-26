# Dashboard Gallery

[Back to the project overview](../README.md)

I organized the report into eight pages, starting with the overall performance of the marketplace and moving into the operational details behind it. I kept the navigation, colors and KPI layout consistent so that the reader can move between topics without having to learn a different interface on each page.

The screenshots show the report in its default filter context. To explore the filters, tooltips and cross-visual interactions, download the [Power BI template](../power-bi/brazil.pbit) and load the original data using the [setup guide](setup-guide.md).

## 1. Executive Overview

![Executive Overview — sales, orders, customers, delivery rate, and performance distributions](../assets/dashboards/01-executive-overview.png)

I designed this page as the starting point for a management review. It brings sales, order volume, customer count and delivery performance together before moving into the more detailed analyses. The product and review distributions help put the headline KPIs into context.

## 2. Sales & Revenue

![Sales and Revenue — monthly sales, year-over-year growth, average order value, and payments](../assets/dashboards/02-sales-and-revenue.png)

Here I wanted to distinguish merchandise sales from payment amounts and freight charges. I limited the detailed monthly sales and average order value trends to months that meet the coverage rule, and only show year-over-year growth when the corresponding prior-year month also qualifies. The headline KPIs still reflect the selected data, including transactions outside those eligible months.

## 3. Product & Seller Performance

![Product and Seller Performance — category rankings, seller rankings, and seller scatter plot](../assets/dashboards/03-product-and-seller-performance.png)

I use both sales value and item volume because a category can rank differently depending on the metric. The seller scatter plot adds a second perspective: it helps identify sellers whose sales value is relatively high or low compared with their order-item volume.

## 4. Logistics & Delivery

![Logistics and Delivery — delivery rates, fulfillment durations, and regional freight costs](../assets/dashboards/04-logistics-and-delivery.png)

The overall delivery rate is not enough to describe the quality of fulfillment. I separated successful delivery from on-time delivery and looked at the distribution of delivery times alongside processing and shipping durations. The freight ranking adds a regional perspective. Dispatch time includes the processing interval, so the three duration measures should not be added together as independent stages.

## 5. Customer Behavior

![Customer Behavior — new and returning customers, repeat purchases, and sales per customer](../assets/dashboards/05-customer-behavior.png)

I separated customer acquisition from repeat purchasing to understand how the observed customer base develops over time. The repeat purchase rate is specific to the available observation window; it is not a lifetime retention estimate. The low-volume months at the edges of the dataset need particular care when interpreting the monthly ratios.

## 6. Customer Satisfaction

![Customer Satisfaction — review scores, rating mix, coverage, and delivery-related comparison](../assets/dashboards/06-customer-satisfaction.png)

I included review coverage alongside the average score so that satisfaction is not interpreted without considering the availability of feedback. The comparison between on-time and delayed orders shows a clear difference in observed ratings, but does not establish that delivery delays alone caused that difference.

## 7. Geographic Analysis

![Geographic Analysis — regional sales map, shipping distance, and interstate order rates](../assets/dashboards/07-geographic-analysis.png)

This page combines regional demand and logistics performance. I kept the state slicer limited to the KPI cards so that the map and ranking charts retain their comparison context. The map uses approximate customer-location coordinates aggregated by state; the plotted positions are not official state centroids, and shipping distances are estimates rather than measured road routes.

## 8. Data Quality & Reliability

![Data Quality and Reliability — missing records, payment discrepancies, and status-level reconciliation](../assets/dashboards/08-data-quality-and-reliability.png)

I wanted the reader to see the limitations of the records rather than assume that a polished report implies perfect data. This page shows missing child records and net payment discrepancies, with breakdowns by month and order status. The record-coverage chart remains a full-dataset reference while the other visuals support investigation of selected subsets.

---

For the reasoning behind the model and report behavior, see [Semantic Model](semantic-model.md) and [Visual Interactions](visual-interactions.md). For the interpretation of the results, see [Business Insights](business-insights.md) and [Known Limitations](known-limitations.md).

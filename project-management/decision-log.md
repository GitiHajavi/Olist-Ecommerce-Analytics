# Design Decision Log

[Project brief](README.md) · [Development log](development-log.md)

These are the choices that had the greatest effect on the reliability or usability of the project. I have kept this record short because the formulas and transformation steps are already documented elsewhere. The important question here is why I chose one approach over another and under what conditions I would change it.

| Decision | Reason and trade-off | When I would revisit it |
|---|---|---|
| Keep separate transactional fact tables | Flattening orders, items, payments and reviews into one table could multiply records and overstate totals. Separate grains avoid that risk, at the cost of more deliberate cross-fact calculations. | If a new business process requires an additional fact or a carefully defined bridge. |
| Separate the customer record key from the person identifier | `customer_id` supports order relationships; `customer_unique_id` identifies repeat customers within the dataset. Using one identifier for both would confuse entity counts. | If a reliable cross-system customer identity becomes available. |
| Preserve incomplete business records | An order without items or a review is still an order. Removing such orders would improve apparent completeness while changing the population being measured. | If verified source corrections establish which records are duplicates or otherwise invalid as business events. |
| Aggregate geolocation by postal prefix before joining | Multiple source observations per prefix would otherwise expand customer and seller rows. Aggregation preserves the model grain, but the coordinates are estimates rather than exact addresses. | If shipment-level locations or more precise reference coordinates become available. |
| Keep the date model explicit | One dedicated calendar with a purchase-date default and four alternate date relationships makes event-date analysis deliberate. It requires the appropriate DAX measure for each alternative event. | If users need simultaneous independent date selections that justify separate role-playing dimensions. |
| Use single-direction relationships | I wanted predictable filter paths. Bidirectional relationships might make more visuals respond but could change denominators or introduce ambiguity. | If a specific use case cannot be solved reliably with a scoped measure or interaction. |
| Separate merchandise sales, freight and payments | The financial fields describe different quantities. Reconciliation exposes differences without turning them into an unverified accounting explanation. | If fee, refund, settlement and accounting records become available. |
| Exclude invalid logistics intervals at calculation level | Negative intervals and missing timestamps make certain durations unreliable, but do not invalidate all other facts about an order. | If source corrections or a new event model provide reliable replacement timestamps. |
| Use dedicated measures for monthly sales trends | Sparse boundary months can distort comparisons. I require recorded item activity on every day of an eligible month and full-month date selection; the rule does not prove source completeness. | If a trusted data-coverage calendar becomes available or the analysis needs an explicitly defined partial-month comparison. |
| Restrict selected visual interactions | Some slicers and charts intentionally affect only compatible KPIs or leave reference rankings unchanged. This avoids presenting a partially filtered ratio as if its entire population had changed. | If the business question or model filter paths change. |
| Keep informational findings separate from failed assertions | A correctly calculated discrepancy or a diagnostic precision difference is not necessarily a formula failure. I want the test record to distinguish these cases. | If an informational finding becomes a business rule with a defensible acceptance threshold. |

The technical implementation and numerical evidence are in the [semantic model](../docs/semantic-model.md), [data cleaning](../docs/data-cleaning.md), [DAX documentation](../docs/dax-measures.md), [interaction documentation](../docs/visual-interactions.md) and [validation report](../docs/validation.md).

## Distribution decision

My preferred public package is the code, documentation, report images and, subject to review, a data-free Power BI template. The original CSVs and the data-bearing PBIX can remain local. A template reduces the amount of source data distributed, but I still need to check it for embedded content, local paths and applicable license conditions. The dataset's terms remain relevant even if the raw CSVs are not uploaded. See the [data attribution and license notes](../DATA-LICENSE.md).

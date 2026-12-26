# Olist E-Commerce Analytics

**Phase 01 · Business Intelligence & Descriptive Analytics · v1.0.0**

A Power BI analysis of marketplace sales, operations, customer experience and data reliability.

`Power BI` · `Power Query (M)` · `DAX` · `Data Modeling` · `Data Quality` · `Validation`

## Why I built this project

I wanted to understand how a marketplace performs beyond the sales figure on a dashboard. Where does its sales volume come from? How long does fulfillment take? Does a late delivery coincide with a worse customer experience? And can I trust the records behind those answers?

As an industrial engineer, I tend to look at these questions as parts of the same system. I started with nine raw CSV files, built a Power BI model around the business processes, and developed eight report pages for both management reporting and more detailed investigation. The most important part of the work for me was making sure that a change in filter context did not silently change the meaning of a KPI.

The report uses historical Olist marketplace data. It is a portfolio project, not an official report by Olist.

## Where I want to take this project

I started with business intelligence because I wanted to understand the data and establish reliable business definitions before building statistical or predictive models. The Power BI report is a complete deliverable in its own right; it also gives me a reference point for future work in Python.

| Phase | Scope | Status |
|---|---|---|
| 01 | Business Intelligence & Descriptive Analytics | Completed — v1.0.0 |
| 02 | Exploratory & Statistical Analysis | Planned |
| 03 | Machine Learning & Predictive Analytics | Planned |
| 04 | Prescriptive Analytics & Optimization | Optional extension |
| 05 | Model Deployment & Monitoring | Optional extension |

For the proposed questions, deliverables and validation criteria for later phases, see my [project roadmap](project-management/roadmap.md). Only Phase 01 is implemented in this release.

## Project at a glance

| Component | Scope |
|---|---:|
| Source CSV files | 9 |
| Orders | 99,441 |
| Order items | 112,650 |
| Unique customers | 96,096 |
| Products ordered | 32,951 |
| Active sellers | 3,095 |
| Semantic model tables | 15 |
| Model relationships | 11 |
| DAX measures | 91 |
| Interactive report pages | 8 |
| Saved validation queries | 21 |

## Questions I wanted to answer

I organized the analysis around seven questions:

- How has merchandise sales performance changed over time, and which periods support meaningful comparisons?
- Which product categories and sellers contribute most to sales and order volume?
- How efficiently are orders processed, shipped, and delivered?
- How effectively does the marketplace acquire customers and generate repeat purchases?
- How does customer satisfaction differ between on-time and delayed orders?
- How do sales, freight costs, and shipping distances vary across Brazilian states?
- Are the underlying records sufficiently complete and financially consistent to support these conclusions?

## Explore the report

![Executive Overview — Olist E-Commerce Analytics](assets/dashboards/01-executive-overview.png)

[View all eight dashboard pages](docs/dashboard-gallery.md) or download the [Power BI template](power-bi/brazil.pbit) and follow the [setup guide](docs/setup-guide.md) to load the original dataset.

| Page | Analytical focus |
|---|---|
| **01 — Executive Overview** | High-level sales, orders, customers, delivery performance, and product and review distributions |
| **02 — Sales & Revenue** | Sales trends, year-over-year growth, average order value, payment methods, and sales by order status |
| **03 — Product & Seller Performance** | Category performance, product demand, seller rankings, and seller sales versus items ordered |
| **04 — Logistics & Delivery** | Delivery reliability, fulfillment durations, late deliveries, and freight costs by state |
| **05 — Customer Behavior** | New and returning customers, repeat purchases, purchase frequency, and sales per customer |
| **06 — Customer Satisfaction** | Review scores, rating distributions, review coverage, and satisfaction by delivery performance |
| **07 — Geographic Analysis** | Regional sales, customer distribution, shipping distances, freight costs, and interstate orders |
| **08 — Data Quality & Reliability** | Missing records, financial reconciliation, and data quality exceptions by order status |

## Data source

The project uses the [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce), an anonymized dataset of marketplace transactions from 2016 to 2018.

The nine source files cover orders, order items, payments, reviews, customers, products, sellers, geolocation, and product category translations.

All monetary values are expressed in Brazilian reais (BRL).

## How I built the model

| Stage | Implementation |
|---|---|
| Data profiling | Row counts, data types, key uniqueness, missing values, duplicates, and exception analysis |
| Data preparation | Power Query transformations, standardized field types, geolocation aggregation, and category translation |
| Semantic modeling | Multiple fact tables at their respective grains, shared dimensions, and controlled relationship directions |
| DAX development | Business measures, time intelligence, rankings, customer segmentation, and validation measures |
| Report design | KPI hierarchy, consistent visual formatting, informative tooltips, and purpose-driven interactions |
| Quality assurance | Baseline regression tests, financial reconciliation, filter-context tests, metadata checks, and visual inspection |

### Decisions that mattered

- **Respect the data grain.** Orders, items, payments, and reviews are maintained as separate fact tables to avoid inflating financial or transactional totals through joins.
- **Distinguish customers from orders.** Unique customers are identified using `customer_unique_id`, rather than treating each `customer_id` as a different person.
- **Control filter propagation.** Relationships are predominantly organized around the order-level fact table, with single-direction filtering. Visual interactions are configured to respect those filter paths.
- **Use explicit measures.** Business calculations are implemented in DAX, with documented definitions and organized display folders, rather than relying on implicit aggregations.
- **Support multiple date contexts.** A dedicated date dimension supports purchase, approval, carrier, delivery, and estimated delivery dates through active and inactive relationships.

## Key results

The following values represent the full dataset in the default report context.

| Indicator | Result |
|---|---:|
| Gross merchandise sales | R$ 13,591,643.70 |
| Delivered merchandise sales | R$ 13,221,498.11 |
| Total payments | R$ 16,008,872.12 |
| Average order value | R$ 136.68 |
| Order delivery rate | 97.02% |
| On-time delivery rate | 93.23% |
| Average delivery time | 12.56 days |
| Repeat purchase rate | 3.12% |
| Average review score | 4.09 / 5 |
| Positive review rate | 77.07% |

### What stood out to me

**Sales concentration.** São Paulo is the largest customer state by merchandise sales, generating approximately R$ 5.20 million, or 38.3% of total sales.

**Delivery and satisfaction.** The average review score is approximately 4.29 for on-time orders and 2.27 for delayed orders. The observed difference of 2.02 points indicates a strong association between delivery performance and customer experience; it does not establish causation.

**Customer retention.** Only 2,997 of the 96,096 distinct customers placed multiple orders within the observed dataset. The 3.12% repeat purchase rate identifies customer retention as an area for further investigation, subject to the available observation period.

## How I handled imperfect data

I found it more useful to keep exceptions visible than to clean them away. An order without items is still an order; a missing delivery timestamp does not cancel a delivered status. I kept the original business population and restricted individual calculations only when the missing or inconsistent field made that calculation unreliable.

The following decisions are examples of that approach:

| Finding | Treatment |
|---|---|
| 775 orders without item records | Retained and reported as a completeness exception |
| 1 order without a payment record | Retained and reported separately |
| 768 orders without review records | Retained; review coverage is measured explicitly |
| R$ 165,318.88 net payment discrepancy | Preserved and reconciled rather than forced to zero |
| Delivered orders with missing delivery timestamps | Retained in delivered order counts but excluded from duration calculations requiring those timestamps |
| Negative logistics durations | Excluded from the relevant duration measures, not automatically deleted from the source |
| Incomplete monthly sales coverage | A separate eligibility rule is applied to the detailed sales trend and YoY analysis |

For the Sales & Revenue page, a month is eligible for the detailed trend analysis when every calendar day has at least one recorded order item and the full month is included in the selected date context. This produces 18 eligible months (February 2017–July 2018) and six comparable YoY months (February–July 2018).

This is a practical coverage criterion, not proof that the dataset contains every transaction. The full dataset remains available for aggregate reporting and other analyses.

## How I checked the results

I checked the model throughout development. When a result changed, I wanted to know whether the change came from the source, the calculation, or a deliberate change to the population being measured.

The final DAX smoke test and the subsequent dedicated data-quality exception run produced the following recorded results:

| Result | Count |
|---|---:|
| Passed checks | 299 |
| Informational / diagnostic results | 17 |
| Failed checks | 0 |
| **Total recorded checks** | **316** |

The checks include repeated baseline controls, composite assertions, and diagnostic outputs; they are not 316 independent test cases. Informational results represent expected exceptions or numerical diagnostics rather than failures.

I also checked key integrity, relationship settings, field metadata, and representative interactions on all eight pages. The final visual refinements did not change the underlying DAX. These results cover the recorded numerical regression and selected report behaviors; they are not an exhaustive test of all possible selections.

I also measured five representative DAX workloads in DAX Studio, with five cold and five warm runs each. The mean warm execution times ranged from 8.00 to 814.40 ms. I use those 50 executions as a local performance baseline, not as additional correctness assertions or a guarantee of report rendering speed. See the [performance benchmark](docs/performance-benchmark.md).

## Technical documentation

If you are reviewing the implementation rather than just the report, these documents describe the data, the design choices and the tests behind it.

| Document | What you will find |
|---|---|
| [Dataset](docs/dataset.md) | Source files, keys and coverage |
| [Data dictionary](docs/data-dictionary.md) | All 80 model columns |
| [Data preparation](docs/data-cleaning.md) | Power Query transformations and exception handling |
| [Semantic model](docs/semantic-model.md) | Grain, relationships and filter paths |
| [DAX measures](docs/dax-measures.md) | All 91 definitions and their analytical scope |
| [Validation](docs/validation.md) | Regression results, diagnostics and reproducibility |
| [Performance benchmark](docs/performance-benchmark.md) | Five workloads and 50 recorded DAX Studio runs |
| [Visual interactions](docs/visual-interactions.md) | Filter and highlight rules by page |
| [Business insights](docs/business-insights.md) | Findings, interpretation and management recommendations |
| [Known limitations](docs/known-limitations.md) | Boundaries of the data and analysis |
| [Dashboard gallery](docs/dashboard-gallery.md) | Screenshots and purpose of all eight pages |
| [Setup guide](docs/setup-guide.md) | Local setup, refresh and revalidation |
| [Data license](DATA-LICENSE.md) | Attribution and reuse conditions |

## Repository structure

```text
Olist-Ecommerce-Analytics/
├── assets/                 # Dashboards, model images, diagrams and icons
├── data/                   # Local data instructions
├── dax/                    # DAX measure definitions
├── docs/                   # Technical documentation
├── power-bi/               # Power BI template and custom theme
├── power-query/            # M code and transformation logic
├── project-management/     # Project decisions and development records
├── validation/             # Validation queries, results and regression tests
└── README.md
```

## Open the report

1. Download or clone the repository.
2. Download the nine original CSV files from Kaggle and place them in `data/raw/`. The repository does not distribute the raw data or my local data-bearing PBIX.
3. Open `power-bi/brazil.pbit` in Power BI Desktop and supply the absolute path to `data/raw/` for `pDataFolder`. Load the model, then save a local PBIX copy if desired.
4. Compare the refreshed model with the baseline in the setup guide before exploring the report pages. The dashboard gallery is available without loading any data.

I built the report in Power BI Desktop. Map rendering depends on internet access and the local map settings. For a full walkthrough and numerical reference values, see the [setup and reproducibility guide](docs/setup-guide.md).

## What the report cannot tell us

- The data represents a historical observation period and should not be interpreted as current marketplace performance.
- Customer retention metrics are affected by the length of the observation window.
- Geographic distances and map positions rely on approximate postal-code coordinates, not exact delivery routes.
- Merchandise sales, freight, and payments are different financial concepts; the dataset does not establish net profit or Olist's recognized revenue.
- Missing records and financial discrepancies limit certain analyses and are explicitly documented rather than concealed.

## Data attribution

Dataset: [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce).

The source dataset is published under the [Creative Commons Attribution-NonCommercial-ShareAlike 4.0 International license (CC BY-NC-SA 4.0)](https://creativecommons.org/licenses/by-nc-sa/4.0/). This portfolio project uses the data for non-commercial analytical demonstration. Any redistribution or adaptation of the source data must comply with the applicable license conditions.

## About me

**Giti Hajavi Seydlari** — Industrial Engineer | Business Intelligence & Data Analytics

My background is in industrial engineering and project control. I bring the same discipline to BI: define the business question, understand the process, verify the numbers and make the result useful to the person making the decision.

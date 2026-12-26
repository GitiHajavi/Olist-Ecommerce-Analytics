# Project Roadmap

## How I plan to develop the project

I want to use the same marketplace dataset to explore increasingly complex analytical questions. I started with BI so that I could understand the business processes, establish reliable KPI definitions and identify the limitations of the data. I do not want to build a predictive model before I know what the underlying records can support.

The first release is a standalone Power BI deliverable. Later phases are plans, not claims of work already completed. I will refine their scope after reviewing the evidence from each preceding phase.

| Phase | Proposed release | Status |
|---|---|---|
| 01 — Business Intelligence & Descriptive Analytics | v1.0.0 | Completed |
| 02 — Exploratory & Statistical Analysis | v2.0.0 (proposed) | Planned |
| 03 — Machine Learning & Predictive Analytics | v3.0.0 (proposed) | Planned |
| 04 — Prescriptive Analytics & Optimization | v4.0.0 (proposed) | Optional |
| 05 — Model Deployment & Monitoring | v5.0.0 (proposed) | Optional |

## Phase 01 — Business Intelligence & Descriptive Analytics

My first objective was to understand what happened in the marketplace and to make the results reproducible. I developed an eight-page Power BI report, a semantic model with 91 DAX measures, and a documented data preparation process. I recorded 316 validation checks (299 passed, 17 informational and none failed) and 50 DAX Studio benchmark executions. The template, source code and supporting evidence are included in this release.

- [Report gallery](../docs/dashboard-gallery.md)
- [Validation evidence](../docs/validation.md)
- [Performance benchmark](../docs/performance-benchmark.md)
- [Setup guide](../docs/setup-guide.md)

## Phase 02 — Exploratory & Statistical Analysis

I want to investigate the patterns I observed in BI rather than simply reproduce the dashboard in Python. My starting questions are whether delivery performance and review scores differ across relevant groups, how demand varies over time, and how customer purchase patterns depend on the observation window.

I plan to use Python for data profiling, distribution analysis, visualization, estimation and appropriate statistical tests. I will reconcile comparable measures against the BI baseline and document sampling assumptions, effect sizes, uncertainty and limitations. I will avoid causal claims based on observational associations alone.

Expected outputs: reproducible notebooks or scripts, a documented analytical dataset, and a concise report of statistical findings.

## Phase 03 — Machine Learning & Predictive Analytics

My initial candidate problem is predicting late deliveries using information that would actually be available at the chosen prediction time. Customer segmentation and review-score prediction are other possible directions. I will choose the final tasks after checking feature availability, sample sizes and business relevance.

I plan to establish simple baselines first, then compare suitable models using consistent evaluation criteria. For time-dependent predictions, I will use chronological validation where appropriate and exclude features that reveal the outcome after the prediction point. I will document preprocessing, feature definitions, model selection, error analysis and limitations. Classification metrics will be selected to reflect class imbalance and the business cost of errors.

Expected outputs: reproducible training and evaluation code, documented features, model comparisons and a model evaluation report. No model has been trained or evaluated as part of Phase 01.

## Optional Phase 04 — Prescriptive Analytics & Optimization

With my background in industrial engineering, I am interested in moving from predicting an outcome to evaluating possible decisions. A potential extension is comparing fulfillment or service-priority policies under explicit cost and capacity assumptions. The available data may not contain all inputs needed for an operational optimization model, so I would distinguish observed quantities from scenario assumptions and test sensitivity before drawing conclusions.

## Optional Phase 05 — Model Deployment & Monitoring

If a predictive model proves useful, I may develop a small reproducible inference pipeline and a monitoring approach. I would treat deployment as a demonstration rather than claim production use, and I would define input validation, model versioning, monitoring metrics and retraining criteria. The historical dataset does not provide a live production stream.

## Principles I will keep across phases

I will preserve source traceability, keep data grain explicit, document changes in metric definitions and separate verified findings from assumptions. I will also keep raw data out of the repository, respect the [dataset license](../DATA-LICENSE.md), and avoid publishing data-bearing outputs without reviewing their reuse conditions. Release tags will identify completed snapshots; the proposed version numbers for later phases may change as the project evolves.

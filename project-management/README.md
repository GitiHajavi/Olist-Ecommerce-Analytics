# Project Management

[Back to the project](../README.md)

## Project brief

I approached this portfolio project as an industrial engineer: start with the business questions, identify the processes and their data, define measurable indicators, and check the results before presenting them. My aim was to build a report that a reader could both use and challenge, rather than a collection of disconnected charts.

The source is Olist's historical Brazilian marketplace dataset. This is an independent portfolio exercise, not a commissioned implementation or an official Olist report. The intended audience is a business or operations analyst, a manager reviewing performance, or a technical reviewer interested in how the model was built.

## Scope and deliverables

| Workstream | Deliverable | Acceptance criterion |
|---|---|---|
| Data preparation | Nine source files profiled; M queries and supporting lookups | Required keys and types are checked, exceptions are documented, and the transactional population is preserved. |
| Semantic modeling | Eight analytical tables and seven measure-hosting tables | Grains are explicit; 11 relationships have the intended cardinality, activity and filter direction. |
| Business calculations | 91 explicit DAX measures and a dedicated date table | Definitions, denominators, units and date contexts are documented; reference results are reconciled. |
| Reporting | Eight interactive Power BI pages | Each page answers a defined business question; interactions respect the model's filter paths. |
| Quality assurance | Saved validation queries and recorded results | Tested assertions meet their expectations; diagnostic exceptions are explained rather than treated as failures to hide. |
| Handover | Source code, report assets, documentation and setup instructions | A reader can understand the design and obtain the original data; the distribution format and license conditions are clear. |

The acceptance criteria describe what I checked or intended to check, not a guarantee that every possible report state has been tested. The recorded evidence and remaining release checks are linked below.

## Outside the scope

I did not build a production data pipeline, a live marketplace monitoring service, a forecast, a machine-learning model, or a financial accounting system. I also did not measure operational improvements at Olist. The work is an analysis of a historical dataset, with recommendations for further investigation.

## Development records

| Document | Purpose |
|---|---|
| [Development log](development-log.md) | How the work progressed and what changed as I tested the model. |
| [Decision log](decision-log.md) | The important design choices, their trade-offs and what I would reconsider. |
| [Release checklist](release-checklist.md) | Checks to complete before distributing the repository or a new version. |

Technical evidence is kept in the main documentation: [data preparation](../docs/data-cleaning.md), [semantic model](../docs/semantic-model.md), [validation](../docs/validation.md), [report interactions](../docs/visual-interactions.md), and [known limitations](../docs/known-limitations.md).

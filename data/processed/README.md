# Processed data

I perform data cleaning and enrichment in Power Query and load the resulting tables into the Power BI semantic model. There is no separate processed CSV layer required to run this project.

I chose to keep the transformation logic with the model so that refreshing the original source files applies the same preparation steps without relying on manually maintained intermediate datasets.

This directory is reserved for optional processed-data exports. No exports are required for the current report, and none are provided here. Any future exports derived from the Olist dataset remain subject to the applicable source-data license.

For the implemented transformations and model structure, see [Data Cleaning](../../docs/data-cleaning.md) and [Semantic Model](../../docs/semantic-model.md). For instructions on reproducing the model from the raw CSV files, see the [Setup Guide](../../docs/setup-guide.md).

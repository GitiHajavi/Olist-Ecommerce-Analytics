# Raw data

I used the [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) as the source for this project. Rather than maintaining another public copy of the dataset, I use the original CSV files locally for model refresh.

Download the dataset from Kaggle and extract these nine files directly into this directory:

- `olist_customers_dataset.csv`
- `olist_geolocation_dataset.csv`
- `olist_order_items_dataset.csv`
- `olist_order_payments_dataset.csv`
- `olist_order_reviews_dataset.csv`
- `olist_orders_dataset.csv`
- `olist_products_dataset.csv`
- `olist_sellers_dataset.csv`
- `product_category_name_translation.csv`

Keep the original filenames, headers and contents. Set the Power Query parameter `pDataFolder` to the absolute path of this directory before refreshing the model. No manual changes to the source CSVs are needed.

The original data is licensed under CC BY-NC-SA 4.0. See [Data License and Attribution](../../DATA-LICENSE.md) for the source attribution and applicable terms, [Dataset](../../docs/dataset.md) for the source profile, and [Setup Guide](../../docs/setup-guide.md) for refresh instructions.

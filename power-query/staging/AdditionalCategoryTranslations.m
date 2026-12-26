let
    // 01. Define Supplementary Category Translations
    // These mappings are not included in the original Olist dataset.
    Source = #table(
        type table [
            product_category_name = text,
            product_category_name_english = text
        ],
        {
            {
                "pc_gamer",
                "gaming_pc"
            },
            {
                "portateis_cozinha_e_preparadores_de_alimentos",
                "small_kitchen_appliances_and_food_processors"
            },
            {
                "unknown",
                "unknown"
            }
        }
    )

in
    Source

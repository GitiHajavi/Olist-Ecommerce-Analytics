let
    // 01. Import Source Data
    Source = Csv.Document(
        File.Contents(pDataFolder & "\olist_products_dataset.csv"),
        [
            Delimiter = ",",
            Columns = 9,
            Encoding = 1252,
            QuoteStyle = QuoteStyle.None
        ]
    ),

    // 02. Promote Column Headers
    #"Promoted Headers" = Table.PromoteHeaders(
        Source,
        [PromoteAllScalars = true]
    ),

    // 03. Define Data Types
    #"Changed Type" = Table.TransformColumnTypes(
        #"Promoted Headers",
        {
            {"product_id", type text},
            {"product_category_name", type text},
            {"product_name_lenght", Int64.Type},
            {"product_description_lenght", Int64.Type},
            {"product_photos_qty", Int64.Type},
            {"product_weight_g", Int64.Type},
            {"product_length_cm", Int64.Type},
            {"product_height_cm", Int64.Type},
            {"product_width_cm", Int64.Type}
        }
    ),

    // 04. Standardize Product Category Names
    #"Standardized Categories" = Table.TransformColumns(
        #"Changed Type",
        {
            {
                "product_category_name",
                each Text.Trim(Text.Clean(Text.Lower(_))),
                type text
            }
        }
    ),

    // 05. Handle Missing Product Categories
    #"Handled Missing Categories" = Table.TransformColumns(
        #"Standardized Categories",
        {
            {
                "product_category_name",
                each if _ = null or _ = ""
                     then "unknown"
                     else _,
                type text
            }
        }
    ),

    // 06. Replace Invalid Zero Weights with Null
    #"Corrected Product Weights" = Table.ReplaceValue(
        #"Handled Missing Categories",
        0,
        null,
        Replacer.ReplaceValue,
        {"product_weight_g"}
    ),

    // 07. Merge Category Translation Lookup
    #"Merged Category Translation" = Table.NestedJoin(
        #"Corrected Product Weights",
        {"product_category_name"},
        CategoryTranslation,
        {"product_category_name"},
        "CategoryTranslation",
        JoinKind.LeftOuter
    ),

    // 08. Expand English Category Names
    #"Expanded Category Translation" = Table.ExpandTableColumn(
        #"Merged Category Translation",
        "CategoryTranslation",
        {"product_category_name_english"},
        {"product_category_name_english"}
    ),
    #"Renamed Columns" = Table.RenameColumns(#"Expanded Category Translation",{{"product_description_lenght", "product_description_lenght"}, {"product_name_lenght", "product_name_lenght"}})

in
    #"Renamed Columns"

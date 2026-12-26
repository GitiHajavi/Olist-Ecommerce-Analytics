let
    // 01. Import Source Data
    Source = Csv.Document(
        File.Contents(pDataFolder & "\product_category_name_translation.csv"),
        [
            Delimiter = ",",
            Columns = 2,
            Encoding = 65001,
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
            {"product_category_name", type text},
            {"product_category_name_english", type text}
        }
    ),

    // 04. Standardize Portuguese and English Category Names
    #"Standardized Categories" = Table.TransformColumns(
        #"Changed Type",
        {
            {
                "product_category_name",
                each Text.Lower(Text.Clean(Text.Trim(_))),
                type text
            },
            {
                "product_category_name_english",
                each Text.Lower(Text.Clean(Text.Trim(_))),
                type text
            }
        }
    ),

    // 05. Append Missing Category Translations
    #"Completed Category Lookup" = Table.Combine(
        {
            #"Standardized Categories",
            AdditionalCategoryTranslations
        }
    )

in
    #"Completed Category Lookup"

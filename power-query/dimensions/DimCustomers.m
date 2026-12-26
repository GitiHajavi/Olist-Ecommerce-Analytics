let
    // 01. Import Source Data
    Source = Csv.Document(
        File.Contents(pDataFolder & "\olist_customers_dataset.csv"),
        [
            Delimiter = ",",
            Columns = 5,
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
            {"customer_id", type text},
            {"customer_unique_id", type text},
            {"customer_zip_code_prefix", type text},
            {"customer_city", type text},
            {"customer_state", type text}
        }
    ),

    // 04. Standardize Customer City Names
    #"Standardized City Names" = Table.TransformColumns(
        #"Changed Type",
        {
            {
                "customer_city",
                each Text.Lower(Text.Clean(Text.Trim(_))),
                type text
            }
        }
    ),

    // 05. Merge Geographical Coordinates
    #"Merged Geolocation" = Table.NestedJoin(
        #"Standardized City Names",
        {"customer_zip_code_prefix"},
        Geolocation,
        {"geolocation_zip_code_prefix"},
        "Geolocation",
        JoinKind.LeftOuter
    ),

    // 06. Expand and Rename Coordinates
    #"Expanded Coordinates" = Table.ExpandTableColumn(
        #"Merged Geolocation",
        "Geolocation",
        {"Latitude", "Longitude"},
        {"customer_latitude", "customer_longitude"}
    )

in
    #"Expanded Coordinates"

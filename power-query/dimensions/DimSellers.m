let
    // 01. Import Source Data
    Source = Csv.Document(
        File.Contents(pDataFolder & "\olist_sellers_dataset.csv"),
        [
            Delimiter = ",",
            Columns = 4,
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
            {"seller_id", type text},
            {"seller_zip_code_prefix", type text},
            {"seller_city", type text},
            {"seller_state", type text}
        }
    ),

    // 04. Standardize Seller City Names
    #"Standardized City Names" = Table.TransformColumns(
        #"Changed Type",
        {
            {
                "seller_city",
                each Text.Lower(Text.Clean(Text.Trim(_))),
                type text
            }
        }
    ),

    // 05. Merge Geographical Coordinates
    #"Merged Geolocation" = Table.NestedJoin(
        #"Standardized City Names",
        {"seller_zip_code_prefix"},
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
        {"seller_latitude", "seller_longitude"}
    )

in
    #"Expanded Coordinates"

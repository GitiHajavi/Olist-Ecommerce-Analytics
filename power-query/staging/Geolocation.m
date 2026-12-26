let
    // 01. Import Source Data
    Source = Csv.Document(
        File.Contents(pDataFolder & "\olist_geolocation_dataset.csv"),
        [
            Delimiter = ",",
            Columns = 5,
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
            {"geolocation_zip_code_prefix", type text},
            {"geolocation_lat", type number},
            {"geolocation_lng", type number},
            {"geolocation_city", type text},
            {"geolocation_state", type text}
        }
    ),

    // 04. Standardize City Names
    #"Standardized City Names" = Table.TransformColumns(
        #"Changed Type",
        {
            {
                "geolocation_city",
                each Text.Lower(Text.Clean(Text.Trim(_))),
                type text
            }
        }
    ),

    // 05. Remove Exact Duplicate Records
    #"Removed Duplicates" = Table.Distinct(
        #"Standardized City Names"
    ),

    // 06. Exclude Missing and Out-of-Bounds Coordinates
    // Apply an approximate bounding box for Brazil
    #"Validated Coordinates" = Table.SelectRows(
        #"Removed Duplicates",
        each
            [geolocation_lat] <> null and
            [geolocation_lng] <> null and
            [geolocation_lat] >= -34 and
            [geolocation_lat] <= 6 and
            [geolocation_lng] >= -74 and
            [geolocation_lng] <= -28
    ),

    // 07. Calculate Representative Coordinates per ZIP Code
    #"Aggregated Geolocation" = Table.Group(
        #"Validated Coordinates",
        {"geolocation_zip_code_prefix"},
        {
            {
                "Latitude",
                each List.Average([geolocation_lat]),
                type nullable number
            },
            {
                "Longitude",
                each List.Average([geolocation_lng]),
                type nullable number
            }
        }
    )

in
    #"Aggregated Geolocation"

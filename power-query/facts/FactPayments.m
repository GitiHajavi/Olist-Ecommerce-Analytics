let
    // 01. Import Source Data
    Source = Csv.Document(
        File.Contents(pDataFolder & "\olist_order_payments_dataset.csv"),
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
            {"order_id", type text},
            {"payment_sequential", Int64.Type},
            {"payment_type", type text},
            {"payment_installments", Int64.Type},
            {"payment_value", Currency.Type}
        }
    )

in
    #"Changed Type"

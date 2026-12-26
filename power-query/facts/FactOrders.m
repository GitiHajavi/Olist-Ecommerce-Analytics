let
    // 01. Import Source Data
    Source = Csv.Document(
        File.Contents(pDataFolder & "\olist_orders_dataset.csv"),
        [
            Delimiter = ",",
            Columns = 8,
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
            {"customer_id", type text},
            {"order_status", type text},
            {"order_purchase_timestamp", type datetime},
            {"order_approved_at", type datetime},
            {"order_delivered_carrier_date", type datetime},
            {"order_delivered_customer_date", type datetime},
            {"order_estimated_delivery_date", type datetime}
        }
    ),

    // 04. Extract Purchase Date
    #"Added Purchase Date" = Table.AddColumn(
        #"Changed Type",
        "PurchaseDate",
        each Date.From([order_purchase_timestamp]),
        type date
    ),

    // 05. Extract Approval Date
    #"Added Approval Date" = Table.AddColumn(
        #"Added Purchase Date",
        "ApprovalDate",
        each Date.From([order_approved_at]),
        type date
    ),

    // 06. Extract Carrier Date
    #"Added Carrier Date" = Table.AddColumn(
        #"Added Approval Date",
        "CarrierDate",
        each Date.From([order_delivered_carrier_date]),
        type date
    ),

    // 07. Extract Delivery Date
    #"Added Delivery Date" = Table.AddColumn(
        #"Added Carrier Date",
        "DeliveryDate",
        each Date.From([order_delivered_customer_date]),
        type date
    ),

    // 08. Extract Estimated Delivery Date
    #"Added Estimated Delivery Date" = Table.AddColumn(
        #"Added Delivery Date",
        "EstimatedDeliveryDate",
        each Date.From([order_estimated_delivery_date]),
        type date
    )

in
    #"Added Estimated Delivery Date"

# Source schema (Postgres)

The source system is a Postgres 16 database that simulates a marketplace's
production OLTP database. The source of truth for the structure is
`docker/postgres/init/01_schema.sql`, which Docker runs automatically on the
first start with an empty volume.

```mermaid
erDiagram
  customers ||--o{ orders : places
  orders ||--o{ order_items : contains
  orders ||--o{ order_payments : paid_by
  products ||--o{ order_items : sold_as
  sellers ||--o{ order_items : fulfills
  customers {
    TEXT customer_id PK
    TEXT customer_unique_id
    TEXT customer_zip_code_prefix
    TEXT customer_city
    TEXT customer_state
  }
  sellers {
    TEXT seller_id PK
    TEXT seller_zip_code_prefix
    TEXT seller_city
    TEXT seller_state
  }
  products {
    TEXT product_id PK
    TEXT product_category_name "nullable"
    INTEGER product_name_lenght "nullable"
    INTEGER product_description_lenght "nullable"
    INTEGER product_photos_qty "nullable"
    INTEGER product_weight_g "nullable"
    INTEGER product_length_cm "nullable"
    INTEGER product_height_cm "nullable"
    INTEGER product_width_cm "nullable"
  }
  orders {
    TEXT order_id PK
    TEXT customer_id FK
    TEXT order_status
    TIMESTAMP order_purchase_timestamp
    TIMESTAMP order_approved_at "nullable"
    TIMESTAMP order_delivered_carrier_date "nullable"
    TIMESTAMP order_delivered_customer_date "nullable"
    TIMESTAMP order_estimated_delivery_date
  }
  order_items {
    TEXT order_id PK, FK
    INTEGER order_item_id PK
    TEXT product_id FK
    TEXT seller_id FK
    TIMESTAMP shipping_limit_date
    NUMERIC price
    NUMERIC freight_value
  }
  order_payments {
    TEXT order_id PK, FK
    INTEGER payment_sequential PK
    TEXT payment_type
    INTEGER payment_installments
    NUMERIC payment_value
  }
```

## Notes

- Identifiers and zip codes are `TEXT` so leading zeros are preserved.
- `price`, `freight_value` and `payment_value` are `NUMERIC(10, 2)` in the SQL.
- Columns marked nullable had blank values in the source data.
- The misspelled `lenght` columns are kept as in the source and are corrected in
  the silver layer.
- The source timestamps carry no timezone, so they are stored as `TIMESTAMP`
  with no timezone assumed.
- Not in Postgres (delivered as CSV file drops): `order_reviews`,
  `geolocation`, `product_category_name_translation`.
- Tables are created parents first, because foreign keys require the
  referenced table to exist.

![Source schema](images/schema.png)

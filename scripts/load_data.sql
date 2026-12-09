-- Full refresh of the source database from the raw CSV files.
-- Safe to re-run: runs as one transaction, so a failure changes nothing.
BEGIN;

TRUNCATE order_payments, order_items, orders, products, sellers, customers;

COPY customers      FROM '/data/raw/olist_customers_dataset.csv'      WITH (FORMAT csv, HEADER true);
COPY sellers        FROM '/data/raw/olist_sellers_dataset.csv'        WITH (FORMAT csv, HEADER true);
COPY products       FROM '/data/raw/olist_products_dataset.csv'       WITH (FORMAT csv, HEADER true);
COPY orders         FROM '/data/raw/olist_orders_dataset.csv'         WITH (FORMAT csv, HEADER true);
COPY order_items    FROM '/data/raw/olist_order_items_dataset.csv'    WITH (FORMAT csv, HEADER true);
COPY order_payments FROM '/data/raw/olist_order_payments_dataset.csv' WITH (FORMAT csv, HEADER true);

COMMIT;

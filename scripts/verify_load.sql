-- Blanks in the source CSVs should have loaded as NULL, not as empty strings.
SELECT
  (SELECT COUNT(*) FROM orders   WHERE order_approved_at IS NULL)           AS approved_null,
  (SELECT COUNT(*) FROM orders   WHERE order_delivered_carrier_date IS NULL) AS carrier_null,
  (SELECT COUNT(*) FROM orders   WHERE order_delivered_customer_date IS NULL) AS customer_null,
  (SELECT COUNT(*) FROM products WHERE product_category_name IS NULL)        AS category_null,
  (SELECT COUNT(*) FROM products WHERE product_category_name = '')           AS category_empty_string,
  (SELECT COUNT(*) FROM products WHERE product_weight_g IS NULL)             AS weight_null;

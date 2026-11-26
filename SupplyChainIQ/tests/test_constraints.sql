
-- Purpose: Verify primary key and foreign key constraints

USE supplychainiq;


-- ------------------------------------------------------------
-- TEST 1: Verify primary keys exist
-- ------------------------------------------------------------

SELECT
    TABLE_NAME,
    COLUMN_NAME,
    CONSTRAINT_NAME
FROM information_schema.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = DATABASE()
  AND TABLE_NAME IN (
      'categories',
      'departments',
      'customers',
      'products',
      'orders',
      'shipping_details',
      'order_items'
  )
  AND CONSTRAINT_NAME = 'PRIMARY'
ORDER BY TABLE_NAME;


-- ------------------------------------------------------------
-- TEST 2: Verify all six foreign key relationships
-- ------------------------------------------------------------

SELECT
    TABLE_NAME AS child_table,
    COLUMN_NAME AS child_column,
    REFERENCED_TABLE_NAME AS parent_table,
    REFERENCED_COLUMN_NAME AS parent_column,
    CONSTRAINT_NAME
FROM information_schema.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = DATABASE()
  AND REFERENCED_TABLE_NAME IS NOT NULL
ORDER BY TABLE_NAME, COLUMN_NAME;


-- ------------------------------------------------------------
-- TEST 3: Check for invalid customer references
-- ------------------------------------------------------------

SELECT COUNT(*) AS invalid_customer_references
FROM orders o
LEFT JOIN customers c
    ON o.customer_id = c.customer_id
WHERE o.customer_id IS NOT NULL
  AND c.customer_id IS NULL;


-- ------------------------------------------------------------
-- TEST 4: Check for invalid product references
-- ------------------------------------------------------------

SELECT COUNT(*) AS invalid_product_references
FROM order_items oi
LEFT JOIN products p
    ON oi.product_id = p.product_id
WHERE oi.product_id IS NOT NULL
  AND p.product_id IS NULL;


-- ------------------------------------------------------------
-- TEST 5: Check for invalid order references
-- ------------------------------------------------------------

SELECT COUNT(*) AS invalid_order_references
FROM order_items oi
LEFT JOIN orders o
    ON oi.order_id = o.order_id
WHERE oi.order_id IS NOT NULL
  AND o.order_id IS NULL;


-- ------------------------------------------------------------
-- TEST 6: Check for invalid shipping references
-- ------------------------------------------------------------

SELECT COUNT(*) AS invalid_shipping_references
FROM shipping_details s
LEFT JOIN orders o
    ON s.order_id = o.order_id
WHERE s.order_id IS NOT NULL
  AND o.order_id IS NULL;


-- ------------------------------------------------------------
-- TEST 7: Check product category references
-- ------------------------------------------------------------

SELECT COUNT(*) AS invalid_category_references
FROM products p
LEFT JOIN categories c
    ON p.category_id = c.category_id
WHERE p.category_id IS NOT NULL
  AND c.category_id IS NULL;


-- ------------------------------------------------------------
-- TEST 8: Check product department references
-- ------------------------------------------------------------

SELECT COUNT(*) AS invalid_department_references
FROM products p
LEFT JOIN departments d
    ON p.department_id = d.department_id
WHERE p.department_id IS NOT NULL
  AND d.department_id IS NULL;


-- ------------------------------------------------------------
-- TEST 9: Verify duplicate primary key values do not exist
-- ------------------------------------------------------------

SELECT
    'categories' AS table_name,
    COUNT(*) AS duplicate_key_groups
FROM (
    SELECT category_id
    FROM categories
    GROUP BY category_id
    HAVING COUNT(*) > 1
) AS duplicates

UNION ALL

SELECT
    'customers',
    COUNT(*)
FROM (
    SELECT customer_id
    FROM customers
    GROUP BY customer_id
    HAVING COUNT(*) > 1
) AS duplicates

UNION ALL

SELECT
    'orders',
    COUNT(*)
FROM (
    SELECT order_id
    FROM orders
    GROUP BY order_id
    HAVING COUNT(*) > 1
) AS duplicates

UNION ALL

SELECT
    'order_items',
    COUNT(*)
FROM (
    SELECT order_item_id
    FROM order_items
    GROUP BY order_item_id
    HAVING COUNT(*) > 1
) AS duplicates;


-- ------------------------------------------------------------
-- TEST 10: Verify foreign key enforcement is enabled
-- ------------------------------------------------------------

SELECT
    @@SESSION.foreign_key_checks AS foreign_key_checks_enabled;

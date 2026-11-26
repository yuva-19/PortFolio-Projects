
-- TEST 01: ORDERS UPDATE AUDIT
-- PURPOSE: Verify old and new JSON values
-- ============================================================

USE supplychainiq;

-- Select an existing order
SET @test_order_id = (
    SELECT order_id
    FROM orders
    ORDER BY order_id
    LIMIT 1
);

-- Capture original status
SET @old_status = (
    SELECT order_status
    FROM orders
    WHERE order_id = @test_order_id
);

-- Start controlled test transaction
START TRANSACTION;

-- Change the order status
UPDATE orders
SET order_status = CASE
    WHEN @old_status = 'COMPLETE' THEN 'PROCESSING'
    ELSE 'COMPLETE'
END
WHERE order_id = @test_order_id;

-- Inspect generated audit record
SELECT
    audit_id,
    table_name,
    record_id,
    operation_type,
    old_values,
    new_values,
    changed_at,
    changed_by
FROM audit_logs
WHERE table_name = 'orders'
  AND record_id = CAST(@test_order_id AS CHAR)
ORDER BY audit_id DESC
LIMIT 1;

-- Roll back test changes
ROLLBACK;

-- Verify original order status was restored
SELECT
    order_id,
    order_status
FROM orders
WHERE order_id = @test_order_id;

-- Verify test audit record was rolled back
SELECT COUNT(*) AS remaining_test_audit_records
FROM audit_logs
WHERE table_name = 'orders'
  AND record_id = CAST(@test_order_id AS CHAR);

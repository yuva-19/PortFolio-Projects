
-- ============================================================
-- SupplyChainIQ | Phase 5: SQL Transaction Testing
-- Purpose: Validate COMMIT, ROLLBACK, SAVEPOINT and procedures
-- Database: supplychainiq | MySQL 8.4+
-- ============================================================

USE supplychainiq;

-- TEST 1: Verify transaction-related stored procedures exist

SELECT
    ROUTINE_NAME,
    ROUTINE_TYPE
FROM information_schema.ROUTINES
WHERE ROUTINE_SCHEMA = 'supplychainiq'
  AND ROUTINE_NAME IN (
      'sp_update_order_status',
      'sp_cancel_order',
      'sp_reschedule_shipping',
      'sp_update_delivery_outcome',
      'sp_modify_order_item',
      'sp_update_order_fulfillment_plan'
  )
ORDER BY ROUTINE_NAME;


-- TEST 2: Verify audit infrastructure exists

SELECT
    TABLE_NAME,
    ENGINE
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'supplychainiq'
  AND TABLE_NAME = 'audit_logs';


-- TEST 3: Create an isolated transactional test table

DROP TEMPORARY TABLE IF EXISTS tmp_transaction_test;

CREATE TEMPORARY TABLE tmp_transaction_test (
    test_id INT PRIMARY KEY,
    test_value VARCHAR(50) NOT NULL
) ENGINE = InnoDB;

INSERT INTO tmp_transaction_test
VALUES
    (1, 'Original A'),
    (2, 'Original B');


-- TEST 4: Test SAVEPOINT and ROLLBACK TO SAVEPOINT

START TRANSACTION;

UPDATE tmp_transaction_test
SET test_value = 'Updated A'
WHERE test_id = 1;

SAVEPOINT before_second_update;

UPDATE tmp_transaction_test
SET test_value = 'Updated B'
WHERE test_id = 2;

-- Undo only the second update
ROLLBACK TO SAVEPOINT before_second_update;

-- Expected:
-- Row 1 = Updated A
-- Row 2 = Original B

SELECT
    test_id,
    test_value,
    CASE
        WHEN test_id = 1 AND test_value = 'Updated A'
            THEN 'PASS'
        WHEN test_id = 2 AND test_value = 'Original B'
            THEN 'PASS'
        ELSE 'FAIL'
    END AS test_result
FROM tmp_transaction_test
ORDER BY test_id;


-- TEST 5: Test full transaction rollback

ROLLBACK;

-- Both rows must return to their original values.

SELECT
    test_id,
    test_value,
    CASE
        WHEN (test_id = 1 AND test_value = 'Original A')
          OR (test_id = 2 AND test_value = 'Original B')
            THEN 'PASS'
        ELSE 'FAIL'
    END AS test_result
FROM tmp_transaction_test
ORDER BY test_id;


-- TEST 6: Verify previously executed multi-table transaction

SELECT
    o.order_id,
    o.order_status,
    s.shipping_mode,
    s.days_for_shipment_scheduled
FROM orders o
JOIN shipping_details s
    ON o.order_id = s.order_id
WHERE o.order_id = 75939;


-- TEST 7: Verify audit records for the multi-table transaction

SELECT
    audit_id,
    table_name,
    record_id,
    operation_type,
    old_values,
    new_values,
    changed_at
FROM audit_logs
WHERE record_id = '75939'
  AND table_name IN ('orders', 'shipping_details')
ORDER BY audit_id;


-- TEST 8: Clean up temporary test table

DROP TEMPORARY TABLE IF EXISTS tmp_transaction_test;

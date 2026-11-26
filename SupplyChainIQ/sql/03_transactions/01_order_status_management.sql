-- PURPOSE: Safely update order status

USE supplychainiq;

DELIMITER $$

-- 1. Remove previous implementation if it exists

DROP PROCEDURE IF EXISTS sp_update_order_status$$


-- 2. Create order status management procedure

CREATE PROCEDURE sp_update_order_status(
    IN p_order_id INT,
    IN p_new_status VARCHAR(50)
)
BEGIN

    -- Variables
    DECLARE v_order_count INT DEFAULT 0;
    DECLARE v_old_status VARCHAR(50);
    DECLARE v_status_count INT DEFAULT 0;

    -- Automatically roll back if an SQL exception occurs
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    -- A. Input validation

    IF p_order_id IS NULL OR p_order_id <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid order ID';
    END IF;

    IF p_new_status IS NULL OR TRIM(p_new_status) = '' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'New order status cannot be empty';
    END IF;

    -- B. Validate requested status

    SELECT COUNT(*)
    INTO v_status_count
    FROM (
        SELECT DISTINCT order_status
        FROM orders
    ) AS available_statuses
    WHERE BINARY available_statuses.order_status =
          BINARY TRIM(p_new_status);

    IF v_status_count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid order status';
    END IF;

    -- C. Start transaction

    START TRANSACTION;

    -- Lock the selected order and retrieve its current status
    SELECT order_status
    INTO v_old_status
    FROM orders
    WHERE order_id = p_order_id
    FOR UPDATE;

    -- D. Check whether order exists

    IF v_old_status IS NULL THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Order does not exist';

    END IF;

    -- E. Update order status

    UPDATE orders
    SET order_status = TRIM(p_new_status)
    WHERE order_id = p_order_id;

    -- F. Commit transaction
    -- Audit trigger executes automatically

    COMMIT;

    -- G. Return operation result

    SELECT
        p_order_id AS order_id,
        v_old_status AS previous_status,
        TRIM(p_new_status) AS new_status,
        'SUCCESS' AS operation_result;

END$$

DELIMITER ;


-- 3. Verify procedure creation

SHOW PROCEDURE STATUS
WHERE Db = 'supplychainiq'
  AND Name = 'sp_update_order_status';

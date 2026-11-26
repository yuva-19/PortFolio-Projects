-- Purpose: Update order and shipping information atomically
-- Tables: orders, shipping_details
-- ============================================================

USE supplychainiq;

DROP PROCEDURE IF EXISTS sp_update_order_fulfillment_plan;

DELIMITER $$

CREATE PROCEDURE sp_update_order_fulfillment_plan(
    IN p_order_id INT,
    IN p_new_order_status VARCHAR(50),
    IN p_new_shipping_mode VARCHAR(50),
    IN p_new_scheduled_days INT
)
BEGIN
    DECLARE v_order_status VARCHAR(50);
    DECLARE v_delivery_status VARCHAR(50);
    DECLARE v_shipping_id INT;

    DECLARE v_order_found INT DEFAULT 1;
    DECLARE v_shipping_found INT DEFAULT 1;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    -- Validate input parameters
    IF p_order_id IS NULL OR p_order_id <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid order ID';
    END IF;

    IF p_new_order_status IS NULL OR TRIM(p_new_order_status) = '' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Order status cannot be empty';
    END IF;

    IF p_new_shipping_mode IS NULL OR TRIM(p_new_shipping_mode) = '' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Shipping mode cannot be empty';
    END IF;

    IF p_new_scheduled_days IS NULL
       OR p_new_scheduled_days < 1
       OR p_new_scheduled_days > 30 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Scheduled days must be between 1 and 30';
    END IF;

    START TRANSACTION;

    -- Lock and retrieve the order
    BEGIN
        DECLARE CONTINUE HANDLER FOR NOT FOUND
            SET v_order_found = 0;

        SELECT order_status
        INTO v_order_status
        FROM orders
        WHERE order_id = p_order_id
        FOR UPDATE;
    END;

    IF v_order_found = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Order not found';
    END IF;

    -- Validate requested order status
    IF NOT EXISTS (
        SELECT 1
        FROM orders
        WHERE order_status = p_new_order_status
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid order status';
    END IF;

    -- Lock and retrieve shipping information
    BEGIN
        DECLARE CONTINUE HANDLER FOR NOT FOUND
            SET v_shipping_found = 0;

        SELECT shipping_id, delivery_status
        INTO v_shipping_id, v_delivery_status
        FROM shipping_details
        WHERE order_id = p_order_id
        FOR UPDATE;
    END;

    IF v_shipping_found = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Shipping record not found';
    END IF;

    -- Reject changes to completed or canceled orders
    IF v_order_status IN ('COMPLETE', 'CLOSED', 'CANCELED')
       OR v_delivery_status = 'Shipping canceled' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Cannot modify completed or canceled fulfilment';
    END IF;

    -- Validate shipping mode against existing dataset values
    IF NOT EXISTS (
        SELECT 1
        FROM shipping_details
        WHERE shipping_mode = p_new_shipping_mode
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid shipping mode';
    END IF;

    -- Update order
    UPDATE orders
    SET order_status = p_new_order_status
    WHERE order_id = p_order_id;

    -- Update associated shipping record
    UPDATE shipping_details
    SET
        shipping_mode = p_new_shipping_mode,
        days_for_shipment_scheduled = p_new_scheduled_days
    WHERE shipping_id = v_shipping_id;

    COMMIT;

    SELECT
        p_order_id AS order_id,
        p_new_order_status AS updated_order_status,
        p_new_shipping_mode AS updated_shipping_mode,
        p_new_scheduled_days AS updated_scheduled_days,
        'SUCCESS' AS result;

END$$

DELIMITER ;

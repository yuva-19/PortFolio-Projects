
-- PURPOSE: Cancel an order and its associated shipment

USE supplychainiq;

DELIMITER $$

DROP PROCEDURE IF EXISTS sp_cancel_order$$

CREATE PROCEDURE sp_cancel_order(
    IN p_order_id INT
)
BEGIN

    DECLARE v_order_status VARCHAR(50);
    DECLARE v_shipping_id INT;
    DECLARE v_delivery_status VARCHAR(50);

    -- Roll back all changes if an SQL error occurs
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    -- --------------------------------------------------------
    -- A. Validate input
    -- --------------------------------------------------------

    IF p_order_id IS NULL OR p_order_id <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid order ID';
    END IF;

    START TRANSACTION;

    -- --------------------------------------------------------
    -- B. Lock and retrieve order
    -- --------------------------------------------------------

    BEGIN
        DECLARE CONTINUE HANDLER FOR NOT FOUND
            SET v_order_status = NULL;

        SELECT order_status
        INTO v_order_status
        FROM orders
        WHERE order_id = p_order_id
        FOR UPDATE;
    END;

    IF v_order_status IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Order does not exist';
    END IF;

    -- --------------------------------------------------------
    -- C. Validate cancellation eligibility
    -- --------------------------------------------------------

    IF v_order_status IN ('CANCELED', 'COMPLETE', 'CLOSED') THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Order cannot be cancelled';
    END IF;

    -- --------------------------------------------------------
    -- D. Lock and retrieve shipping record
    -- --------------------------------------------------------

    BEGIN
        DECLARE CONTINUE HANDLER FOR NOT FOUND
            SET v_shipping_id = NULL;

        SELECT shipping_id, delivery_status
        INTO v_shipping_id, v_delivery_status
        FROM shipping_details
        WHERE order_id = p_order_id
        FOR UPDATE;
    END;

    IF v_shipping_id IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Shipping record does not exist';
    END IF;

    -- --------------------------------------------------------
    -- E. Update order status
    -- --------------------------------------------------------

    UPDATE orders
    SET order_status = 'CANCELED'
    WHERE order_id = p_order_id;

    -- --------------------------------------------------------
    -- F. Update shipping status
    -- --------------------------------------------------------

    UPDATE shipping_details
    SET delivery_status = 'Shipping canceled'
    WHERE shipping_id = v_shipping_id;

    -- --------------------------------------------------------
    -- G. Commit both changes
    -- Audit triggers execute automatically
    -- --------------------------------------------------------

    COMMIT;

    -- --------------------------------------------------------
    -- H. Return result
    -- --------------------------------------------------------

    SELECT
        p_order_id AS order_id,
        v_order_status AS previous_order_status,
        'CANCELED' AS new_order_status,
        v_delivery_status AS previous_delivery_status,
        'Shipping canceled' AS new_delivery_status,
        'SUCCESS' AS operation_result;

END$$

DELIMITER ;


-- ------------------------------------------------------------
-- Verify procedure
-- ------------------------------------------------------------

SHOW PROCEDURE STATUS
WHERE Db = 'supplychainiq'
  AND Name = 'sp_cancel_order';

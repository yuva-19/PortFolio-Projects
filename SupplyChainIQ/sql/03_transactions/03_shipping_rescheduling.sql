-- PURPOSE: Reschedule an order's shipping duration

USE supplychainiq;

-- ============================================================
-- PART A: UPDATE SHIPPING AUDIT TRIGGER
-- Include days_for_shipment_scheduled in audit coverage
-- ============================================================

DROP TRIGGER IF EXISTS trg_shipping_after_update;

DELIMITER $$

CREATE TRIGGER trg_shipping_after_update
AFTER UPDATE ON shipping_details
FOR EACH ROW
BEGIN

    -- Audit only when a selected business-critical field changes
    IF NOT (
        OLD.order_id <=> NEW.order_id
        AND OLD.shipping_mode <=> NEW.shipping_mode
        AND OLD.delivery_status <=> NEW.delivery_status
        AND OLD.days_for_shipment_scheduled
            <=> NEW.days_for_shipment_scheduled
        AND OLD.shipping_date <=> NEW.shipping_date
        AND OLD.late_delivery_risk <=> NEW.late_delivery_risk
    ) THEN

        INSERT INTO audit_logs (
            table_name,
            record_id,
            operation_type,
            old_values,
            new_values,
            changed_by
        )
        VALUES (
            'shipping_details',
            CAST(NEW.shipping_id AS CHAR),
            'UPDATE',

            JSON_OBJECT(
                'order_id', OLD.order_id,
                'shipping_mode', OLD.shipping_mode,
                'delivery_status', OLD.delivery_status,
                'days_for_shipment_scheduled',
                    OLD.days_for_shipment_scheduled,
                'shipping_date', OLD.shipping_date,
                'late_delivery_risk', OLD.late_delivery_risk
            ),

            JSON_OBJECT(
                'order_id', NEW.order_id,
                'shipping_mode', NEW.shipping_mode,
                'delivery_status', NEW.delivery_status,
                'days_for_shipment_scheduled',
                    NEW.days_for_shipment_scheduled,
                'shipping_date', NEW.shipping_date,
                'late_delivery_risk', NEW.late_delivery_risk
            ),

            USER()
        );

    END IF;

END$$

DELIMITER ;


-- ============================================================
-- PART B: CREATE SHIPPING RESCHEDULING PROCEDURE
-- ============================================================

DELIMITER $$

DROP PROCEDURE IF EXISTS sp_reschedule_shipping$$

CREATE PROCEDURE sp_reschedule_shipping(
    IN p_order_id INT,
    IN p_new_scheduled_days INT
)
BEGIN

    DECLARE v_shipping_id INT DEFAULT NULL;
    DECLARE v_delivery_status VARCHAR(50);
    DECLARE v_old_scheduled_days INT;

    -- Automatically roll back if an SQL exception occurs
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

    -- Project-defined operational limit: 1 to 30 days
    IF p_new_scheduled_days IS NULL
       OR p_new_scheduled_days < 1
       OR p_new_scheduled_days > 30 THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Scheduled shipping days must be between 1 and 30';

    END IF;

    START TRANSACTION;

    -- --------------------------------------------------------
    -- B. Find and lock the shipping record
    -- --------------------------------------------------------

    BEGIN
        DECLARE CONTINUE HANDLER FOR NOT FOUND
            SET v_shipping_id = NULL;

        SELECT
            shipping_id,
            delivery_status,
            days_for_shipment_scheduled
        INTO
            v_shipping_id,
            v_delivery_status,
            v_old_scheduled_days
        FROM shipping_details
        WHERE order_id = p_order_id
        FOR UPDATE;
    END;

    IF v_shipping_id IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Shipping record does not exist';
    END IF;

    -- --------------------------------------------------------
    -- C. Validate shipment eligibility
    -- --------------------------------------------------------

    IF v_delivery_status = 'Shipping canceled' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Cannot reschedule a cancelled shipment';
    END IF;

    -- --------------------------------------------------------
    -- D. Update scheduled shipping duration
    -- --------------------------------------------------------

    UPDATE shipping_details
    SET days_for_shipment_scheduled = p_new_scheduled_days
    WHERE shipping_id = v_shipping_id;

    -- --------------------------------------------------------
    -- E. Commit transaction
    -- Shipping UPDATE trigger records the change
    -- --------------------------------------------------------

    COMMIT;

    -- --------------------------------------------------------
    -- F. Return operation result
    -- --------------------------------------------------------

    SELECT
        p_order_id AS order_id,
        v_shipping_id AS shipping_id,
        v_old_scheduled_days AS previous_scheduled_days,
        p_new_scheduled_days AS new_scheduled_days,
        'SUCCESS' AS operation_result;

END$$

DELIMITER ;


-- ============================================================
-- PART C: VERIFY PROCEDURE AND TRIGGER
-- ============================================================

SHOW PROCEDURE STATUS
WHERE Db = 'supplychainiq'
  AND Name = 'sp_reschedule_shipping';

SHOW TRIGGERS FROM supplychainiq
WHERE `Table` = 'shipping_details';

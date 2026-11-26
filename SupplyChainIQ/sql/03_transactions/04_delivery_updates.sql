-- FILE: 04_delivery_updates.sql
-- PURPOSE: Record actual delivery outcomes
-- ============================================================

USE supplychainiq;

-- ============================================================
-- PART A: UPDATE SHIPPING AUDIT TRIGGER
-- Include actual shipping days in audit snapshots
-- ============================================================

DROP TRIGGER IF EXISTS trg_shipping_after_update;

DELIMITER $$

CREATE TRIGGER trg_shipping_after_update
AFTER UPDATE ON shipping_details
FOR EACH ROW
BEGIN

    -- Check whether any selected business-critical field changed
    IF NOT (
        OLD.order_id <=> NEW.order_id
        AND OLD.shipping_mode <=> NEW.shipping_mode
        AND OLD.delivery_status <=> NEW.delivery_status
        AND OLD.days_for_shipping_real
            <=> NEW.days_for_shipping_real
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
                'days_for_shipping_real',
                    OLD.days_for_shipping_real,
                'days_for_shipment_scheduled',
                    OLD.days_for_shipment_scheduled,
                'shipping_date', OLD.shipping_date,
                'late_delivery_risk', OLD.late_delivery_risk
            ),

            JSON_OBJECT(
                'order_id', NEW.order_id,
                'shipping_mode', NEW.shipping_mode,
                'delivery_status', NEW.delivery_status,
                'days_for_shipping_real',
                    NEW.days_for_shipping_real,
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
-- PART B: CREATE DELIVERY UPDATE PROCEDURE
-- ============================================================

DELIMITER $$

DROP PROCEDURE IF EXISTS sp_update_delivery_outcome$$

CREATE PROCEDURE sp_update_delivery_outcome(
    IN p_order_id INT,
    IN p_actual_shipping_days INT
)
BEGIN

    DECLARE v_shipping_id INT DEFAULT NULL;
    DECLARE v_delivery_status VARCHAR(50);
    DECLARE v_scheduled_days INT;
    DECLARE v_new_delivery_status VARCHAR(50);
    DECLARE v_new_late_risk TINYINT;

    -- Roll back automatically if an SQL exception occurs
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

    IF p_actual_shipping_days IS NULL
       OR p_actual_shipping_days < 0
       OR p_actual_shipping_days > 30 THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Actual shipping days must be between 0 and 30';

    END IF;

    START TRANSACTION;

    -- --------------------------------------------------------
    -- B. Retrieve and lock shipping record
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
            v_scheduled_days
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
            'Cannot update a cancelled shipment';
    END IF;

    IF v_scheduled_days IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Scheduled shipping duration is unavailable';
    END IF;

    -- --------------------------------------------------------
    -- D. Calculate delivery outcome
    -- --------------------------------------------------------

    IF p_actual_shipping_days > v_scheduled_days THEN

        SET v_new_delivery_status = 'Late delivery';
        SET v_new_late_risk = 1;

    ELSEIF p_actual_shipping_days < v_scheduled_days THEN

        SET v_new_delivery_status = 'Advance shipping';
        SET v_new_late_risk = 0;

    ELSE

        SET v_new_delivery_status = 'Shipping on time';
        SET v_new_late_risk = 0;

    END IF;

    -- --------------------------------------------------------
    -- E. Update delivery information
    -- --------------------------------------------------------

    UPDATE shipping_details
    SET
        days_for_shipping_real = p_actual_shipping_days,
        delivery_status = v_new_delivery_status,
        late_delivery_risk = v_new_late_risk
    WHERE shipping_id = v_shipping_id;

    -- --------------------------------------------------------
    -- F. Commit transaction
    -- Audit trigger captures the changes
    -- --------------------------------------------------------

    COMMIT;

    -- --------------------------------------------------------
    -- G. Return operation result
    -- --------------------------------------------------------

    SELECT
        p_order_id AS order_id,
        v_shipping_id AS shipping_id,
        v_scheduled_days AS scheduled_shipping_days,
        p_actual_shipping_days AS actual_shipping_days,
        v_new_delivery_status AS delivery_status,
        v_new_late_risk AS late_delivery_risk,
        'SUCCESS' AS operation_result;

END$$

DELIMITER ;


-- ============================================================
-- PART C: VERIFY IMPLEMENTATION
-- ============================================================

SHOW PROCEDURE STATUS
WHERE Db = 'supplychainiq'
  AND Name = 'sp_update_delivery_outcome';

SHOW TRIGGERS FROM supplychainiq
WHERE `Table` = 'shipping_details';

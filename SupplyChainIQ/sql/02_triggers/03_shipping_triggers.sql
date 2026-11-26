
-- PURPOSE: Audit shipping and delivery operations
-- TABLE: shipping_details
-- ============================================================

USE supplychainiq;

DELIMITER $$


-- ------------------------------------------------------------
-- 1. AFTER INSERT TRIGGER
-- Records newly created shipping records
-- ------------------------------------------------------------

CREATE TRIGGER trg_shipping_after_insert
AFTER INSERT ON shipping_details
FOR EACH ROW
BEGIN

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
        'INSERT',
        NULL,
        JSON_OBJECT(
            'order_id', NEW.order_id,
            'shipping_mode', NEW.shipping_mode,
            'delivery_status', NEW.delivery_status,
            'days_for_shipping_real', NEW.days_for_shipping_real,
            'days_for_shipment_scheduled', NEW.days_for_shipment_scheduled,
            'shipping_date', NEW.shipping_date,
            'late_delivery_risk', NEW.late_delivery_risk
        ),
        USER()
    );

END$$


-- ------------------------------------------------------------
-- 2. AFTER UPDATE TRIGGER
-- Records only meaningful changes to audited columns
-- ------------------------------------------------------------

CREATE TRIGGER trg_shipping_after_update
AFTER UPDATE ON shipping_details
FOR EACH ROW
BEGIN

    IF NOT (
        (OLD.order_id <=> NEW.order_id)
        AND (OLD.shipping_mode <=> NEW.shipping_mode)
        AND (OLD.delivery_status <=> NEW.delivery_status)
        AND (OLD.days_for_shipping_real <=> NEW.days_for_shipping_real)
        AND (OLD.days_for_shipment_scheduled <=> NEW.days_for_shipment_scheduled)
        AND (OLD.shipping_date <=> NEW.shipping_date)
        AND (OLD.late_delivery_risk <=> NEW.late_delivery_risk)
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
                'days_for_shipping_real', OLD.days_for_shipping_real,
                'days_for_shipment_scheduled', OLD.days_for_shipment_scheduled,
                'shipping_date', OLD.shipping_date,
                'late_delivery_risk', OLD.late_delivery_risk
            ),

            JSON_OBJECT(
                'order_id', NEW.order_id,
                'shipping_mode', NEW.shipping_mode,
                'delivery_status', NEW.delivery_status,
                'days_for_shipping_real', NEW.days_for_shipping_real,
                'days_for_shipment_scheduled', NEW.days_for_shipment_scheduled,
                'shipping_date', NEW.shipping_date,
                'late_delivery_risk', NEW.late_delivery_risk
            ),

            USER()
        );

    END IF;

END$$


-- ------------------------------------------------------------
-- 3. AFTER DELETE TRIGGER
-- Preserves shipping information before deletion
-- ------------------------------------------------------------

CREATE TRIGGER trg_shipping_after_delete
AFTER DELETE ON shipping_details
FOR EACH ROW
BEGIN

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
        CAST(OLD.shipping_id AS CHAR),
        'DELETE',

        JSON_OBJECT(
            'order_id', OLD.order_id,
            'shipping_mode', OLD.shipping_mode,
            'delivery_status', OLD.delivery_status,
            'days_for_shipping_real', OLD.days_for_shipping_real,
            'days_for_shipment_scheduled', OLD.days_for_shipment_scheduled,
            'shipping_date', OLD.shipping_date,
            'late_delivery_risk', OLD.late_delivery_risk
        ),

        NULL,
        USER()
    );

END$$


DELIMITER ;


-- ------------------------------------------------------------
-- 4. Verify shipping trigger creation
-- ------------------------------------------------------------

SHOW TRIGGERS FROM supplychainiq
WHERE `Table` = 'shipping_details';

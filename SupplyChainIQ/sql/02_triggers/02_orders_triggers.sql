
-- PURPOSE: Audit INSERT, UPDATE and DELETE operations
-- TABLE: orders

USE supplychainiq;

DELIMITER $$


-- ------------------------------------------------------------
-- 1. AFTER INSERT TRIGGER
-- Records newly inserted orders
-- ------------------------------------------------------------

CREATE TRIGGER trg_orders_after_insert
AFTER INSERT ON orders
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
        'orders',
        CAST(NEW.order_id AS CHAR),
        'INSERT',
        NULL,
        JSON_OBJECT(
            'customer_id', NEW.customer_id,
            'order_status', NEW.order_status,
            'order_type', NEW.order_type,
            'market', NEW.market
        ),
        USER()
    );

END$$


-- ------------------------------------------------------------
-- 2. AFTER UPDATE TRIGGER
-- Records changes only when audited columns change
-- ------------------------------------------------------------

CREATE TRIGGER trg_orders_after_update
AFTER UPDATE ON orders
FOR EACH ROW
BEGIN

    IF NOT (
        (OLD.customer_id <=> NEW.customer_id)
        AND (OLD.order_status <=> NEW.order_status)
        AND (OLD.order_type <=> NEW.order_type)
        AND (OLD.market <=> NEW.market)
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
            'orders',
            CAST(NEW.order_id AS CHAR),
            'UPDATE',

            JSON_OBJECT(
                'customer_id', OLD.customer_id,
                'order_status', OLD.order_status,
                'order_type', OLD.order_type,
                'market', OLD.market
            ),

            JSON_OBJECT(
                'customer_id', NEW.customer_id,
                'order_status', NEW.order_status,
                'order_type', NEW.order_type,
                'market', NEW.market
            ),

            USER()
        );

    END IF;

END$$


-- ------------------------------------------------------------
-- 3. AFTER DELETE TRIGGER
-- Preserves values of deleted orders
-- ------------------------------------------------------------

CREATE TRIGGER trg_orders_after_delete
AFTER DELETE ON orders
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
        'orders',
        CAST(OLD.order_id AS CHAR),
        'DELETE',
        JSON_OBJECT(
            'customer_id', OLD.customer_id,
            'order_status', OLD.order_status,
            'order_type', OLD.order_type,
            'market', OLD.market
        ),
        NULL,
        USER()
    );

END$$


DELIMITER ;


-- ------------------------------------------------------------
-- 4. Verify trigger creation
-- ------------------------------------------------------------

SHOW TRIGGERS FROM supplychainiq
WHERE `Table` = 'orders';

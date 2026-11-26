-- PURPOSE: Audit order-item operations
-- TABLE: order_items
-- ============================================================

USE supplychainiq;

DELIMITER $$


-- ------------------------------------------------------------
-- 1. AFTER INSERT TRIGGER
-- Records newly inserted order items
-- ------------------------------------------------------------

CREATE TRIGGER trg_order_items_after_insert
AFTER INSERT ON order_items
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
        'order_items',
        CAST(NEW.order_item_id AS CHAR),
        'INSERT',
        NULL,
        JSON_OBJECT(
            'order_id', NEW.order_id,
            'product_id', NEW.product_id,
            'quantity', NEW.quantity,
            'product_price', NEW.product_price,
            'discount', NEW.discount,
            'discount_rate', NEW.discount_rate,
            'sales', NEW.sales
        ),
        USER()
    );

END$$


-- ------------------------------------------------------------
-- 2. AFTER UPDATE TRIGGER
-- Records changes only when selected columns change
-- ------------------------------------------------------------

CREATE TRIGGER trg_order_items_after_update
AFTER UPDATE ON order_items
FOR EACH ROW
BEGIN

    IF NOT (
        (OLD.order_id <=> NEW.order_id)
        AND (OLD.product_id <=> NEW.product_id)
        AND (OLD.quantity <=> NEW.quantity)
        AND (OLD.product_price <=> NEW.product_price)
        AND (OLD.discount <=> NEW.discount)
        AND (OLD.discount_rate <=> NEW.discount_rate)
        AND (OLD.sales <=> NEW.sales)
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
            'order_items',
            CAST(NEW.order_item_id AS CHAR),
            'UPDATE',

            JSON_OBJECT(
                'order_id', OLD.order_id,
                'product_id', OLD.product_id,
                'quantity', OLD.quantity,
                'product_price', OLD.product_price,
                'discount', OLD.discount,
                'discount_rate', OLD.discount_rate,
                'sales', OLD.sales
            ),

            JSON_OBJECT(
                'order_id', NEW.order_id,
                'product_id', NEW.product_id,
                'quantity', NEW.quantity,
                'product_price', NEW.product_price,
                'discount', NEW.discount,
                'discount_rate', NEW.discount_rate,
                'sales', NEW.sales
            ),

            USER()
        );

    END IF;

END$$


-- ------------------------------------------------------------
-- 3. AFTER DELETE TRIGGER
-- Preserves deleted order-item information
-- ------------------------------------------------------------

CREATE TRIGGER trg_order_items_after_delete
AFTER DELETE ON order_items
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
        'order_items',
        CAST(OLD.order_item_id AS CHAR),
        'DELETE',

        JSON_OBJECT(
            'order_id', OLD.order_id,
            'product_id', OLD.product_id,
            'quantity', OLD.quantity,
            'product_price', OLD.product_price,
            'discount', OLD.discount,
            'discount_rate', OLD.discount_rate,
            'sales', OLD.sales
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
WHERE `Table` = 'order_items';

-- PURPOSE: Audit product catalogue operations
-- TABLE: products
-- ============================================================

USE supplychainiq;

DELIMITER $$


-- ------------------------------------------------------------
-- 1. AFTER INSERT TRIGGER
-- Records newly created products
-- ------------------------------------------------------------

CREATE TRIGGER trg_products_after_insert
AFTER INSERT ON products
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
        'products',
        CAST(NEW.product_id AS CHAR),
        'INSERT',
        NULL,
        JSON_OBJECT(
            'product_name', NEW.product_name,
            'product_price', NEW.product_price,
            'category_id', NEW.category_id,
            'department_id', NEW.department_id
        ),
        USER()
    );

END$$


-- ------------------------------------------------------------
-- 2. AFTER UPDATE TRIGGER
-- Records only meaningful changes to audited columns
-- ------------------------------------------------------------

CREATE TRIGGER trg_products_after_update
AFTER UPDATE ON products
FOR EACH ROW
BEGIN

    IF NOT (
        (OLD.product_name <=> NEW.product_name)
        AND (OLD.product_price <=> NEW.product_price)
        AND (OLD.category_id <=> NEW.category_id)
        AND (OLD.department_id <=> NEW.department_id)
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
            'products',
            CAST(NEW.product_id AS CHAR),
            'UPDATE',

            JSON_OBJECT(
                'product_name', OLD.product_name,
                'product_price', OLD.product_price,
                'category_id', OLD.category_id,
                'department_id', OLD.department_id
            ),

            JSON_OBJECT(
                'product_name', NEW.product_name,
                'product_price', NEW.product_price,
                'category_id', NEW.category_id,
                'department_id', NEW.department_id
            ),

            USER()
        );

    END IF;

END$$


-- ------------------------------------------------------------
-- 3. AFTER DELETE TRIGGER
-- Preserves deleted product information
-- ------------------------------------------------------------

CREATE TRIGGER trg_products_after_delete
AFTER DELETE ON products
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
        'products',
        CAST(OLD.product_id AS CHAR),
        'DELETE',

        JSON_OBJECT(
            'product_name', OLD.product_name,
            'product_price', OLD.product_price,
            'category_id', OLD.category_id,
            'department_id', OLD.department_id
        ),

        NULL,
        USER()
    );

END$$


DELIMITER ;


-- ------------------------------------------------------------
-- 4. Verify product trigger creation
-- ------------------------------------------------------------

SHOW TRIGGERS FROM supplychainiq
WHERE `Table` = 'products';

-- PURPOSE: Audit customer information changes
-- TABLE: customers
-- ============================================================

USE supplychainiq;

DELIMITER $$


-- ------------------------------------------------------------
-- 1. AFTER INSERT TRIGGER
-- Records newly created customers
-- ------------------------------------------------------------

CREATE TRIGGER trg_customers_after_insert
AFTER INSERT ON customers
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
        'customers',
        CAST(NEW.customer_id AS CHAR),
        'INSERT',
        NULL,
        JSON_OBJECT(
            'customer_segment', NEW.customer_segment,
            'customer_city', NEW.customer_city,
            'customer_state', NEW.customer_state,
            'customer_country', NEW.customer_country
        ),
        USER()
    );

END$$


-- ------------------------------------------------------------
-- 2. AFTER UPDATE TRIGGER
-- Records only meaningful changes to audited columns
-- ------------------------------------------------------------

CREATE TRIGGER trg_customers_after_update
AFTER UPDATE ON customers
FOR EACH ROW
BEGIN

    IF NOT (
        (OLD.customer_segment <=> NEW.customer_segment)
        AND (OLD.customer_city <=> NEW.customer_city)
        AND (OLD.customer_state <=> NEW.customer_state)
        AND (OLD.customer_country <=> NEW.customer_country)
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
            'customers',
            CAST(NEW.customer_id AS CHAR),
            'UPDATE',

            JSON_OBJECT(
                'customer_segment', OLD.customer_segment,
                'customer_city', OLD.customer_city,
                'customer_state', OLD.customer_state,
                'customer_country', OLD.customer_country
            ),

            JSON_OBJECT(
                'customer_segment', NEW.customer_segment,
                'customer_city', NEW.customer_city,
                'customer_state', NEW.customer_state,
                'customer_country', NEW.customer_country
            ),

            USER()
        );

    END IF;

END$$


-- ------------------------------------------------------------
-- 3. AFTER DELETE TRIGGER
-- Preserves customer information before deletion
-- ------------------------------------------------------------

CREATE TRIGGER trg_customers_after_delete
AFTER DELETE ON customers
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
        'customers',
        CAST(OLD.customer_id AS CHAR),
        'DELETE',

        JSON_OBJECT(
            'customer_segment', OLD.customer_segment,
            'customer_city', OLD.customer_city,
            'customer_state', OLD.customer_state,
            'customer_country', OLD.customer_country
        ),

        NULL,
        USER()
    );

END$$


DELIMITER ;


-- ------------------------------------------------------------
-- 4. Verify customer trigger creation
-- ------------------------------------------------------------

SHOW TRIGGERS FROM supplychainiq
WHERE `Table` = 'customers';

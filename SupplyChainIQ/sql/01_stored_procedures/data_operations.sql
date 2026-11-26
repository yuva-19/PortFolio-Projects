-- Purpose: Database monitoring and data validation procedures


USE supplychainiq;

-- ------------------------------------------------------------
-- 1. Get Database Table Row Counts
-- Concepts: OUT parameters
-- ------------------------------------------------------------

DROP PROCEDURE IF EXISTS sp_get_database_row_counts;

DELIMITER $$

CREATE PROCEDURE sp_get_database_row_counts(
    OUT p_staging_rows INT,
    OUT p_order_rows INT,
    OUT p_order_item_rows INT
)
BEGIN

    SELECT COUNT(*)
    INTO p_staging_rows
    FROM stg_supply_chain;

    SELECT COUNT(*)
    INTO p_order_rows
    FROM orders;

    SELECT COUNT(*)
    INTO p_order_item_rows
    FROM order_items;

END$$

DELIMITER ;


-- ------------------------------------------------------------
-- 2. Validate Order Item References
-- Concepts: OUT parameters, data validation
-- ------------------------------------------------------------

DROP PROCEDURE IF EXISTS sp_validate_order_item_references;

DELIMITER $$

CREATE PROCEDURE sp_validate_order_item_references(
    OUT p_invalid_order_refs INT,
    OUT p_invalid_product_refs INT
)
BEGIN

    SELECT COUNT(*)
    INTO p_invalid_order_refs

    FROM order_items oi

    LEFT JOIN orders o
        ON oi.order_id = o.order_id

    WHERE o.order_id IS NULL;


    SELECT COUNT(*)
    INTO p_invalid_product_refs

    FROM order_items oi

    LEFT JOIN products p
        ON oi.product_id = p.product_id

    WHERE p.product_id IS NULL;

END$$

DELIMITER ;

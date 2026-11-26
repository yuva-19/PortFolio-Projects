-- Purpose: Order and customer-related stored procedures



USE supplychainiq;

-- ------------------------------------------------------------
-- 1. Get Complete Order Details
-- Concepts: IN parameter, joins, stored procedure
-- ------------------------------------------------------------

DROP PROCEDURE IF EXISTS sp_get_order_details;

DELIMITER $$

CREATE PROCEDURE sp_get_order_details(
    IN p_order_id INT
)
BEGIN

    IF p_order_id IS NULL OR p_order_id <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid order ID';
    END IF;

    SELECT
        o.order_id,
        o.customer_id,
        o.order_date,
        o.order_status,
        o.order_type,
        o.market,

        oi.order_item_id,
        oi.product_id,
        p.product_name,
        oi.quantity,
        oi.sales,
        oi.discount,
        oi.order_item_total,

        sd.shipping_mode,
        sd.delivery_status,
        sd.days_for_shipping_real,
        sd.days_for_shipment_scheduled,
        sd.late_delivery_risk

    FROM orders o

    INNER JOIN order_items oi
        ON o.order_id = oi.order_id

    INNER JOIN products p
        ON oi.product_id = p.product_id

    LEFT JOIN shipping_details sd
        ON o.order_id = sd.order_id

    WHERE o.order_id = p_order_id;

END$$

DELIMITER ;


-- ------------------------------------------------------------
-- 2. Get Customer Order History
-- Concepts: IN parameter, GROUP BY, aggregation
-- ------------------------------------------------------------

DROP PROCEDURE IF EXISTS sp_get_customer_order_history;

DELIMITER $$

CREATE PROCEDURE sp_get_customer_order_history(
    IN p_customer_id INT
)
BEGIN

    IF p_customer_id IS NULL OR p_customer_id <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid customer ID';
    END IF;

    SELECT
        o.order_id,
        o.order_date,
        o.order_status,
        o.market,

        COUNT(oi.order_item_id) AS total_items,
        SUM(oi.quantity) AS total_quantity,
        ROUND(SUM(oi.sales), 2) AS order_sales

    FROM orders o

    INNER JOIN order_items oi
        ON o.order_id = oi.order_id

    WHERE o.customer_id = p_customer_id

    GROUP BY
        o.order_id,
        o.order_date,
        o.order_status,
        o.market

    ORDER BY o.order_date DESC;

END$$

DELIMITER ;


-- ------------------------------------------------------------
-- 3. Get Orders Within a Date Range
-- Concepts: Multiple IN parameters, validation
-- ------------------------------------------------------------

DROP PROCEDURE IF EXISTS sp_get_orders_by_date_range;

DELIMITER $$

CREATE PROCEDURE sp_get_orders_by_date_range(
    IN p_start_date DATE,
    IN p_end_date DATE
)
BEGIN

    IF p_start_date IS NULL OR p_end_date IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Start date and end date are required';
    END IF;

    IF p_start_date > p_end_date THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Start date cannot be after end date';
    END IF;

    SELECT
        o.order_id,
        o.customer_id,
        o.order_date,
        o.order_status,
        o.market,

        COUNT(oi.order_item_id) AS total_items,
        ROUND(SUM(oi.sales), 2) AS order_sales

    FROM orders o

    INNER JOIN order_items oi
        ON o.order_id = oi.order_id

    WHERE o.order_date >= p_start_date
      AND o.order_date < DATE_ADD(p_end_date, INTERVAL 1 DAY)

    GROUP BY
        o.order_id,
        o.customer_id,
        o.order_date,
        o.order_status,
        o.market

    ORDER BY o.order_date;

END$$

DELIMITER ;
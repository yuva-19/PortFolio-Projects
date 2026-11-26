-- Purpose: Modify order item quantity and discount rate

USE supplychainiq;

DROP PROCEDURE IF EXISTS sp_modify_order_item;

DELIMITER $$

CREATE PROCEDURE sp_modify_order_item(
    IN p_order_item_id INT,
    IN p_new_quantity INT,
    IN p_new_discount_rate DECIMAL(10,4)
)
BEGIN
    DECLARE v_old_quantity INT;
    DECLARE v_product_price DECIMAL(10,2);

    DECLARE v_new_sales DECIMAL(12,2);
    DECLARE v_new_discount DECIMAL(12,2);
    DECLARE v_new_total DECIMAL(12,2);

    DECLARE v_item_exists INT DEFAULT 1;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    -- Validate inputs
    IF p_order_item_id IS NULL OR p_order_item_id <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid order item ID';
    END IF;

    IF p_new_quantity IS NULL OR p_new_quantity <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Quantity must be greater than zero';
    END IF;

    IF p_new_discount_rate IS NULL
       OR p_new_discount_rate < 0
       OR p_new_discount_rate > 1 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Discount rate must be between 0 and 1';
    END IF;

    START TRANSACTION;

    -- Lock the order item before modification
    BEGIN
        DECLARE CONTINUE HANDLER FOR NOT FOUND
            SET v_item_exists = 0;

        SELECT quantity, product_price
        INTO v_old_quantity, v_product_price
        FROM order_items
        WHERE order_item_id = p_order_item_id
        FOR UPDATE;
    END;

    IF v_item_exists = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Order item not found';
    END IF;

    -- Recalculate financial values
    SET v_new_sales = ROUND(
        p_new_quantity * v_product_price, 2
    );

    SET v_new_discount = ROUND(
        v_new_sales * p_new_discount_rate, 2
    );

    SET v_new_total = v_new_sales - v_new_discount;

    -- Update order item
    UPDATE order_items
    SET
        quantity = p_new_quantity,
        discount_rate = p_new_discount_rate,
        sales = v_new_sales,
        discount = v_new_discount,
        order_item_total = v_new_total
    WHERE order_item_id = p_order_item_id;

    COMMIT;

    -- Return updated values
    SELECT
        p_order_item_id AS order_item_id,
        v_old_quantity AS previous_quantity,
        p_new_quantity AS updated_quantity,
        v_product_price AS product_price,
        v_new_sales AS updated_sales,
        v_new_discount AS updated_discount,
        p_new_discount_rate AS updated_discount_rate,
        v_new_total AS updated_order_item_total,
        'SUCCESS' AS result;

END$$

DELIMITER ;

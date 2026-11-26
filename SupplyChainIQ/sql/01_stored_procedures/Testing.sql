
USE supplychainiq;


CALL sp_get_order_details(7);

CALL sp_get_customer_order_history(4530);

CALL sp_get_orders_by_date_range(
    '2015-01-01',
    '2015-01-10'
);

CALL sp_get_database_row_counts(
    @staging_rows,
    @order_rows,
    @order_item_rows
);

SELECT
    @staging_rows AS staging_records,
    @order_rows AS order_records,
    @order_item_rows AS order_item_records;



CALL sp_validate_order_item_references(
    @invalid_order_refs,
    @invalid_product_refs
);

SELECT
    @invalid_order_refs AS invalid_order_references,
    @invalid_product_refs AS invalid_product_references;


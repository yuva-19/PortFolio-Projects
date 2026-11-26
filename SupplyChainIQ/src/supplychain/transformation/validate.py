
"""
SupplyChainIQ
File: transformation/validate.py

Validate transformed relational datasets before loading.
"""

import pandas as pd


PRIMARY_KEYS = {
    "categories": "category_id",
    "departments": "department_id",
    "customers": "customer_id",
    "products": "product_id",
    "orders": "order_id",
    "shipping_details": "order_id",
    "order_items": "order_item_id",
}


FOREIGN_KEYS = [
    ("products", "category_id", "categories", "category_id"),
    ("products", "department_id", "departments", "department_id"),
    ("orders", "customer_id", "customers", "customer_id"),
    ("order_items", "order_id", "orders", "order_id"),
    ("order_items", "product_id", "products", "product_id"),
    ("shipping_details", "order_id", "orders", "order_id"),
]


REQUIRED_COLUMNS = {
    "categories": ["category_id", "category_name"],
    "departments": ["department_id", "department_name"],
    "customers": ["customer_id"],
    "products": ["product_id", "category_id", "department_id"],
    "orders": ["order_id", "customer_id", "order_date"],
    "shipping_details": ["order_id", "shipping_date"],
    "order_items": ["order_item_id", "order_id", "product_id"],
}


def validate_transformed_data(
    tables: dict[str, pd.DataFrame],
) -> bool:
    """
    Validate transformed datasets.

    Raises ValueError when a data quality rule fails.
    """

    expected_tables = set(PRIMARY_KEYS)

    if set(tables) != expected_tables:
        raise ValueError(
            "Unexpected transformed table collection."
        )

    # Check table structure, primary keys and required values.
    for table_name, primary_key in PRIMARY_KEYS.items():
        df = tables[table_name]

        missing_columns = (
            set(REQUIRED_COLUMNS[table_name]) - set(df.columns)
        )

        if missing_columns:
            raise ValueError(
                f"{table_name}: missing columns {sorted(missing_columns)}"
            )

        if df.empty:
            raise ValueError(
                f"{table_name}: transformed table is empty."
            )

        if df[primary_key].isna().any():
            raise ValueError(
                f"{table_name}: NULL primary key found."
            )

        if df[primary_key].duplicated().any():
            raise ValueError(
                f"{table_name}: duplicate primary key found."
            )

    # Validate foreign key references.
    for child_table, child_column, parent_table, parent_column in FOREIGN_KEYS:

        child_values = set(
            tables[child_table][child_column].dropna()
        )

        parent_values = set(
            tables[parent_table][parent_column].dropna()
        )

        invalid_values = child_values - parent_values

        if invalid_values:
            raise ValueError(
                f"{child_table}.{child_column}: "
                f"{len(invalid_values)} invalid references found."
            )

        if tables[child_table][child_column].isna().any():
            raise ValueError(
                f"{child_table}.{child_column}: NULL foreign key found."
            )

    # Business-specific validation.
    shipping = tables["shipping_details"]

    if not shipping["late_delivery_risk"].isin([0, 1]).all():
        raise ValueError(
            "Shipping: late_delivery_risk must contain only 0 or 1."
        )

    items = tables["order_items"]

    if (items["quantity"] <= 0).any():
        raise ValueError(
            "Order items: quantity must be positive."
        )

    if (items["discount_rate"] < 0).any() or (
        items["discount_rate"] > 1
    ).any():
        raise ValueError(
            "Order items: discount_rate must be between 0 and 1."
        )

    return True

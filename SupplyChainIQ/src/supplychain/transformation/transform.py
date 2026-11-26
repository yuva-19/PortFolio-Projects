
"""
SupplyChainIQ
File: transformation/transform.py

Transform cleaned source records into relational datasets.
"""

import pandas as pd


def _prepare_dimension(
    df: pd.DataFrame,
    columns: list[str],
    primary_key: str,
    table_name: str,
) -> pd.DataFrame:
    """
    Remove identical duplicate records and detect conflicting
    records sharing the same primary key.
    """

    result = df[columns].drop_duplicates().copy()

    if result[primary_key].isna().any():
        raise ValueError(
            f"{table_name}: NULL primary key detected."
        )

    if result[primary_key].duplicated().any():
        raise ValueError(
            f"{table_name}: conflicting records share a primary key."
        )

    return result.reset_index(drop=True)


def transform_data(df: pd.DataFrame) -> dict[str, pd.DataFrame]:
    """
    Split the cleaned source DataFrame into relational datasets.

    Returns:
        Dictionary containing seven DataFrames.
    """

    required_columns = {
        "category_id",
        "category_name",
        "department_id",
        "department_name",
        "customer_id",
        "product_id",
        "order_id",
        "order_item_id",
        "order_date",
        "shipping_date",
    }

    missing = required_columns - set(df.columns)

    if missing:
        raise ValueError(
            f"Transformation input is missing columns: {sorted(missing)}"
        )

    # 1. Categories
    categories = _prepare_dimension(
        df,
        ["category_id", "category_name"],
        "category_id",
        "categories",
    )

    # 2. Departments
    departments = _prepare_dimension(
        df,
        ["department_id", "department_name"],
        "department_id",
        "departments",
    )

    # 3. Customers
    customers = _prepare_dimension(
        df,
        [
            "customer_id",
            "customer_city",
            "customer_country",
            "customer_segment",
            "customer_state",
            "latitude",
            "longitude",
        ],
        "customer_id",
        "customers",
    )

    # 4. Products
    products = _prepare_dimension(
        df,
        [
            "product_id",
            "product_name",
            "catalog_product_price",
            "category_id",
            "department_id",
        ],
        "product_id",
        "products",
    ).rename(columns={
        "catalog_product_price": "product_price"
    })

    # 5. Orders
    orders = _prepare_dimension(
        df,
        [
            "order_id",
            "customer_id",
            "order_date",
            "order_status",
            "order_type",
            "market",
        ],
        "order_id",
        "orders",
    )

    # 6. Shipping details
    shipping_details = _prepare_dimension(
        df,
        [
            "order_id",
            "shipping_mode",
            "delivery_status",
            "days_for_shipping_real",
            "days_for_shipment_scheduled",
            "shipping_date",
            "late_delivery_risk",
        ],
        "order_id",
        "shipping_details",
    )

    # 7. Order items
    order_items = _prepare_dimension(
        df,
        [
            "order_item_id",
            "order_id",
            "product_id",
            "quantity",
            "item_product_price",
            "discount",
            "discount_rate",
            "sales",
            "order_item_total",
            "profit_per_order",
            "benefit_per_order",
            "sales_per_customer",
            "profit_ratio",
        ],
        "order_item_id",
        "order_items",
    ).rename(columns={
        "item_product_price": "product_price"
    })

    return {
        "categories": categories,
        "departments": departments,
        "customers": customers,
        "products": products,
        "orders": orders,
        "shipping_details": shipping_details,
        "order_items": order_items,
    }

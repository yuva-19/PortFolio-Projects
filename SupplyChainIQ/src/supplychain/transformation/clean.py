
"""
SupplyChainIQ
File: src/supplychain/transformation/clean.py

Purpose:
    Standardize DataCo source column names.
    Clean text fields.
    Convert dates and numeric columns.
    Preserve original records and identifiers.
"""

import logging

import pandas as pd

logger = logging.getLogger(__name__)


# Map original DataCo column names to project-standard names.
COLUMN_MAPPING = {
    "Type": "order_type",
    "Days for shipping (real)": "days_for_shipping_real",
    "Days for shipment (scheduled)": "days_for_shipment_scheduled",
    "Benefit per order": "benefit_per_order",
    "Sales per customer": "sales_per_customer",
    "Delivery Status": "delivery_status",
    "Late_delivery_risk": "late_delivery_risk",
    "Category Name": "category_name",
    "Customer City": "customer_city",
    "Customer Country": "customer_country",
    "Customer Segment": "customer_segment",
    "Customer State": "customer_state",
    "Department Id": "department_id",
    "Department Name": "department_name",
    "Latitude": "latitude",
    "Longitude": "longitude",
    "Market": "market",
    "Order City": "order_city",
    "Order Country": "order_country",
    "Order Customer Id": "customer_id",
    "order date (DateOrders)": "order_date",
    "Order Id": "order_id",
    "Order Item Cardprod Id": "product_id",
    "Order Item Discount": "discount",
    "Order Item Discount Rate": "discount_rate",
    "Order Item Id": "order_item_id",
    "Order Item Product Price": "item_product_price",
    "Order Item Profit Ratio": "profit_ratio",
    "Order Item Quantity": "quantity",
    "Sales": "sales",
    "Order Item Total": "order_item_total",
    "Order Profit Per Order": "profit_per_order",
    "Order Region": "order_region",
    "Order State": "order_state",
    "Order Status": "order_status",
    "Product Category Id": "category_id",
    "Product Name": "product_name",
    "Product Price": "catalog_product_price",
    "shipping date (DateOrders)": "shipping_date",
    "Shipping Mode": "shipping_mode",
}


# Columns requiring datetime conversion.
DATE_COLUMNS = [
    "order_date",
    "shipping_date",
]


# Numeric columns requiring explicit numeric conversion.
NUMERIC_COLUMNS = [
    "days_for_shipping_real",
    "days_for_shipment_scheduled",
    "benefit_per_order",
    "sales_per_customer",
    "late_delivery_risk",
    "department_id",
    "latitude",
    "longitude",
    "customer_id",
    "order_id",
    "product_id",
    "discount",
    "discount_rate",
    "order_item_id",
    "item_product_price",
    "profit_ratio",
    "quantity",
    "sales",
    "order_item_total",
    "profit_per_order",
    "category_id",
    "catalog_product_price",
]


def clean_source_data(df: pd.DataFrame) -> pd.DataFrame:
    """
    Clean and standardize the extracted DataFrame.

    Operations:
        1. Validate source columns.
        2. Rename source columns.
        3. Strip whitespace from text fields.
        4. Convert date columns.
        5. Convert numeric columns.

    Original row count and identifiers are preserved.
    Invalid conversions become NaN/NaT and are handled
    by the validation layer.
    """

    if not isinstance(df, pd.DataFrame):
        raise TypeError("Input must be a pandas DataFrame.")

    if df.empty:
        raise ValueError("Cannot clean an empty DataFrame.")

    # Check for missing source columns.
    missing_columns = set(COLUMN_MAPPING.keys()) - set(df.columns)

    if missing_columns:
        raise ValueError(
            f"Missing source columns: {sorted(missing_columns)}"
        )

    # Prevent accidental duplicate columns after renaming.
    renamed_columns = [
        COLUMN_MAPPING.get(column, column)
        for column in df.columns
    ]

    if len(renamed_columns) != len(set(renamed_columns)):
        raise ValueError(
            "Duplicate column names detected after standardization."
        )

    original_row_count = len(df)

    # Standardize column names.
    cleaned = df.rename(columns=COLUMN_MAPPING).copy()

    # Clean text columns.
    text_columns = cleaned.select_dtypes(
        include=["object", "string"]
    ).columns

    for column in text_columns:
        cleaned[column] = cleaned[column].str.strip()

        # Convert empty strings to missing values.
        cleaned[column] = cleaned[column].replace("", pd.NA)



    # Convert date columns using the DataCo datetime format.
    for column in DATE_COLUMNS:
        cleaned[column] = pd.to_datetime(
        cleaned[column],
        format="%Y-%m-%d %H:%M:%S",
        errors="coerce"
        )

    # Convert numeric columns.
    for column in NUMERIC_COLUMNS:
        cleaned[column] = pd.to_numeric(
            cleaned[column],
            errors="coerce"
        )

    # Ensure no records were accidentally removed.
    if len(cleaned) != original_row_count:
        raise RuntimeError(
            "Row count changed unexpectedly during cleaning."
        )

    logger.info(
        "Cleaning completed successfully: %s rows, %s columns.",
        len(cleaned),
        len(cleaned.columns),
    )

    return cleaned

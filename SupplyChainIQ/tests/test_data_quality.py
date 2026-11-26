
"""
SupplyChainIQ
File: tests/test_data_quality.py

Purpose:
    Test cleaning, transformation and data quality validation.
"""

import sys
from pathlib import Path

import pandas as pd
import pytest

# Make src package accessible to pytest.
PROJECT_ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(PROJECT_ROOT / "src"))

from supplychain.transformation.clean import clean_source_data
from supplychain.transformation.transform import transform_data
from supplychain.transformation.validate import validate_transformed_data


@pytest.fixture
def sample_source_data():
    """Create a small dataset following the actual DataCo schema."""

    base_row = {
        "Type": "DEBIT",
        "Days for shipping (real)": 3,
        "Days for shipment (scheduled)": 4,
        "Benefit per order": 10.0,
        "Sales per customer": 50.0,
        "Delivery Status": "Advance shipping",
        "Late_delivery_risk": 0,
        "Category Name": "Test Category",
        "Customer City": "Chennai",
        "Customer Country": "India",
        "Customer Segment": "Consumer",
        "Customer State": "Tamil Nadu",
        "Department Id": 40,
        "Department Name": "Test Department",
        "Latitude": 13.0827,
        "Longitude": 80.2707,
        "Market": "Asia Pacific",
        "Order City": "Chennai",
        "Order Country": "India",
        "Order Customer Id": 10,
        "order date (DateOrders)": "2017-01-10 10:00:00",
        "Order Id": 1001,
        "Order Item Cardprod Id": 20,
        "Order Item Discount": 5.0,
        "Order Item Discount Rate": 0.10,
        "Order Item Id": 1,
        "Order Item Product Price": 50.0,
        "Order Item Profit Ratio": 0.20,
        "Order Item Quantity": 1,
        "Sales": 50.0,
        "Order Item Total": 45.0,
        "Order Profit Per Order": 10.0,
        "Order Region": "South Asia",
        "Order State": "Tamil Nadu",
        "Order Status": "PROCESSING",
        "Product Category Id": 30,
        "Product Name": "Test Product",
        "Product Price": 50.0,
        "shipping date (DateOrders)": "2017-01-13 10:00:00",
        "Shipping Mode": "Standard Class",
    }

    second_row = base_row.copy()
    second_row.update({
        "Order Item Id": 2,
        "Order Item Quantity": 2,
        "Order Item Product Price": 50.0,
        "Order Item Discount": 10.0,
        "Order Item Discount Rate": 0.10,
        "Sales": 100.0,
        "Order Item Total": 90.0,
    })

    return pd.DataFrame([base_row, second_row])


@pytest.fixture
def transformed_tables(sample_source_data):
    """Prepare transformed tables for validation tests."""

    cleaned = clean_source_data(sample_source_data)
    return transform_data(cleaned)


def test_cleaning_standardizes_column_names(sample_source_data):
    """Verify source headers are converted to project names."""

    cleaned = clean_source_data(sample_source_data)

    assert "order_id" in cleaned.columns
    assert "customer_id" in cleaned.columns
    assert "shipping_mode" in cleaned.columns
    assert "Order Id" not in cleaned.columns


def test_cleaning_preserves_all_source_rows(sample_source_data):
    """Verify cleaning does not remove records."""

    cleaned = clean_source_data(sample_source_data)

    assert len(cleaned) == len(sample_source_data)
    assert cleaned["order_item_id"].tolist() == [1, 2]


def test_date_columns_are_converted(sample_source_data):
    """Verify date fields have datetime types."""

    cleaned = clean_source_data(sample_source_data)

    assert pd.api.types.is_datetime64_any_dtype(
        cleaned["order_date"]
    )

    assert pd.api.types.is_datetime64_any_dtype(
        cleaned["shipping_date"]
    )


def test_invalid_date_becomes_missing(sample_source_data):
    """Invalid dates should become NaT for validation."""

    sample_source_data.loc[
        0, "order date (DateOrders)"
    ] = "invalid-date"

    cleaned = clean_source_data(sample_source_data)

    assert pd.isna(cleaned.loc[0, "order_date"])


def test_transform_creates_seven_relational_tables(transformed_tables):
    """Verify all expected relational datasets are generated."""

    expected_tables = {
        "categories",
        "departments",
        "customers",
        "products",
        "orders",
        "shipping_details",
        "order_items",
    }

    assert set(transformed_tables.keys()) == expected_tables


def test_transform_produces_expected_record_counts(transformed_tables):
    """Verify dimension and fact table record counts."""

    assert len(transformed_tables["categories"]) == 1
    assert len(transformed_tables["departments"]) == 1
    assert len(transformed_tables["customers"]) == 1
    assert len(transformed_tables["products"]) == 1
    assert len(transformed_tables["orders"]) == 1
    assert len(transformed_tables["shipping_details"]) == 1
    assert len(transformed_tables["order_items"]) == 2


def test_transformed_data_passes_validation(transformed_tables):
    """Valid relational datasets should pass all checks."""

    assert validate_transformed_data(transformed_tables) is True


def test_duplicate_primary_key_is_rejected(transformed_tables):
    """Duplicate order item identifiers must fail validation."""

    items = transformed_tables["order_items"]

    items.loc[1, "order_item_id"] = items.loc[0, "order_item_id"]

    with pytest.raises(ValueError, match="duplicate primary key"):
        validate_transformed_data(transformed_tables)


def test_invalid_foreign_key_is_rejected(transformed_tables):
    """Invalid product references must fail validation."""

    items = transformed_tables["order_items"]

    items.loc[0, "product_id"] = 999999

    with pytest.raises(ValueError, match="invalid references"):
        validate_transformed_data(transformed_tables)


def test_invalid_late_delivery_risk_is_rejected(transformed_tables):
    """Late delivery risk must contain only 0 or 1."""

    shipping = transformed_tables["shipping_details"]

    shipping.loc[0, "late_delivery_risk"] = 2

    with pytest.raises(ValueError, match="late_delivery_risk"):
        validate_transformed_data(transformed_tables)


def test_invalid_discount_rate_is_rejected(transformed_tables):
    """Discount rate must remain between zero and one."""

    items = transformed_tables["order_items"]

    items.loc[0, "discount_rate"] = 1.5

    with pytest.raises(ValueError, match="discount_rate"):
        validate_transformed_data(transformed_tables)

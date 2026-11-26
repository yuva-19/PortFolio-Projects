
"""
SupplyChainIQ
File: tests/test_pipeline.py

Purpose:
    Test ETL pipeline orchestration and error handling.
"""

import sys
from pathlib import Path
from unittest.mock import Mock

import pandas as pd
import pytest

PROJECT_ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(PROJECT_ROOT / "src"))

import supplychain.pipeline as pipeline


@pytest.fixture
def mock_data():
    """Provide small mock datasets."""

    raw = pd.DataFrame({"source": [1, 2]})
    cleaned = pd.DataFrame({"cleaned": [1, 2]})
    tables = {"orders": pd.DataFrame({"order_id": [1, 2]})}

    return raw, cleaned, tables


@pytest.fixture
def mock_engine():
    """Provide a mock database engine."""

    return Mock()


def test_pipeline_executes_successfully(
    monkeypatch, mock_data, mock_engine
):
    """Verify successful pipeline orchestration."""

    raw, cleaned, tables = mock_data

    monkeypatch.setattr(
        pipeline, "extract_source_data", lambda: raw
    )
    monkeypatch.setattr(
        pipeline, "clean_source_data", lambda df: cleaned
    )
    monkeypatch.setattr(
        pipeline, "transform_data", lambda df: tables
    )
    monkeypatch.setattr(
        pipeline, "validate_transformed_data", lambda data: True
    )
    monkeypatch.setattr(
        pipeline, "get_engine", lambda: mock_engine
    )
    monkeypatch.setattr(
        pipeline, "test_connection", lambda engine: True
    )
    monkeypatch.setattr(
        pipeline,
        "load_pipeline_data",
        lambda **kwargs: {"orders": "SKIPPED"},
    )

    report = pipeline.run_pipeline()

    assert report["status"] == "SUCCESS"
    assert report["source_rows"] == 2
    assert report["validation"] == "PASSED"
    assert report["load_results"]["orders"] == "SKIPPED"

    mock_engine.dispose.assert_called_once()


def test_pipeline_stops_when_validation_fails(
    monkeypatch, mock_data, mock_engine
):
    """Verify invalid data prevents database loading."""

    raw, cleaned, tables = mock_data

    monkeypatch.setattr(
        pipeline, "extract_source_data", lambda: raw
    )
    monkeypatch.setattr(
        pipeline, "clean_source_data", lambda df: cleaned
    )
    monkeypatch.setattr(
        pipeline, "transform_data", lambda df: tables
    )

    def fail_validation(data):
        raise ValueError("Invalid dataset")

    monkeypatch.setattr(
        pipeline, "validate_transformed_data", fail_validation
    )

    monkeypatch.setattr(
        pipeline, "get_engine", lambda: mock_engine
    )

    with pytest.raises(ValueError, match="Invalid dataset"):
        pipeline.run_pipeline()

    mock_engine.dispose.assert_not_called()


def test_pipeline_disposes_engine_after_loading_failure(
    monkeypatch, mock_data, mock_engine
):
    """Verify database resources are released after failure."""

    raw, cleaned, tables = mock_data

    monkeypatch.setattr(
        pipeline, "extract_source_data", lambda: raw
    )
    monkeypatch.setattr(
        pipeline, "clean_source_data", lambda df: cleaned
    )
    monkeypatch.setattr(
        pipeline, "transform_data", lambda df: tables
    )
    monkeypatch.setattr(
        pipeline, "validate_transformed_data", lambda data: True
    )
    monkeypatch.setattr(
        pipeline, "get_engine", lambda: mock_engine
    )
    monkeypatch.setattr(
        pipeline, "test_connection", lambda engine: True
    )

    def fail_loading(**kwargs):
        raise RuntimeError("Database loading failed")

    monkeypatch.setattr(
        pipeline, "load_pipeline_data", fail_loading
    )

    with pytest.raises(RuntimeError, match="Database loading failed"):
        pipeline.run_pipeline()

    mock_engine.dispose.assert_called_once()

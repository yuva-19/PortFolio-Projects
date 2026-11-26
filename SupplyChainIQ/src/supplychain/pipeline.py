
"""
SupplyChainIQ
File: src/supplychain/pipeline.py

Purpose:
    Orchestrate the complete ETL pipeline.

Workflow:
    Extract -> Clean -> Transform -> Validate -> Load
"""

import logging

from supplychain.ingestion.extract import extract_source_data
from supplychain.transformation.clean import clean_source_data
from supplychain.transformation.transform import transform_data
from supplychain.transformation.validate import validate_transformed_data
from supplychain.database import get_engine, test_connection
from supplychain.loading.load import load_pipeline_data


logger = logging.getLogger(__name__)


def run_pipeline() -> dict:
    """
    Execute the complete SupplyChainIQ ETL pipeline.

    Returns:
        Dictionary containing execution status and row counts.
    """

    engine = None

    try:
        logger.info("=" * 60)
        logger.info("SupplyChainIQ ETL Pipeline Started")
        logger.info("=" * 60)

        # ------------------------------------------------
        # 1. EXTRACT
        # ------------------------------------------------
        logger.info("STEP 1: Extracting source data")

        raw_df = extract_source_data()

        logger.info(
            "Extraction successful: %s rows, %s columns",
            len(raw_df),
            len(raw_df.columns),
        )

        # ------------------------------------------------
        # 2. CLEAN
        # ------------------------------------------------
        logger.info("STEP 2: Cleaning source data")

        clean_df = clean_source_data(raw_df)

        logger.info(
            "Cleaning successful: %s rows, %s columns",
            len(clean_df),
            len(clean_df.columns),
        )

        # ------------------------------------------------
        # 3. TRANSFORM
        # ------------------------------------------------
        logger.info("STEP 3: Transforming relational datasets")

        tables = transform_data(clean_df)

        row_counts = {
            table_name: len(df)
            for table_name, df in tables.items()
        }

        for table_name, count in row_counts.items():
            logger.info("%s: %s records prepared", table_name, count)

        # ------------------------------------------------
        # 4. VALIDATE
        # ------------------------------------------------
        logger.info("STEP 4: Validating transformed datasets")

        validate_transformed_data(tables)

        logger.info("Data validation successful.")

        # ------------------------------------------------
        # 5. DATABASE CONNECTION
        # ------------------------------------------------
        logger.info("STEP 5: Connecting to MySQL")

        engine = get_engine()

        test_connection(engine)

        logger.info("MySQL connection successful.")

        # ------------------------------------------------
        # 6. LOAD
        # ------------------------------------------------
        logger.info("STEP 6: Loading datasets into MySQL")

        load_results = load_pipeline_data(
            engine=engine,
            raw_df=raw_df,
            tables=tables,
        )

        logger.info("Database loading process completed.")

        # ------------------------------------------------
        # 7. PIPELINE SUMMARY
        # ------------------------------------------------
        report = {
            "status": "SUCCESS",
            "source_rows": len(raw_df),
            "source_columns": len(raw_df.columns),
            "cleaned_rows": len(clean_df),
            "validation": "PASSED",
            "table_row_counts": row_counts,
            "load_results": load_results,
        }

        logger.info("=" * 60)
        logger.info("SupplyChainIQ ETL Pipeline Completed")
        logger.info("Status: %s", report["status"])
        logger.info("=" * 60)

        return report

    except Exception:
        logger.exception("SupplyChainIQ ETL Pipeline Failed")
        raise

    finally:
        if engine is not None:
            engine.dispose()
            logger.info("Database engine disposed.")

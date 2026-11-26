
"""
SupplyChainIQ
File: src/supplychain/loading/load.py

Purpose:
    Safely load source and transformed datasets into MySQL.

Features:
    - Transactional loading
    - Existing-data protection
    - Row-count verification
    - Foreign-key-aware loading order
    - Automatic shipping_id generation
    - Protection against bulk loading with audit triggers active
"""

import logging

import pandas as pd
from sqlalchemy import text
from sqlalchemy.engine import Engine

logger = logging.getLogger(__name__)


STAGING_TABLE = "stg_supply_chain"

NORMALIZED_TABLES = [
    "categories",
    "departments",
    "customers",
    "products",
    "orders",
    "shipping_details",
    "order_items",
]


def get_table_count(connection, table_name: str) -> int:
    """Return the current number of records in a project table."""

    allowed_tables = {STAGING_TABLE, *NORMALIZED_TABLES}

    if table_name not in allowed_tables:
        raise ValueError(f"Unsupported table: {table_name}")

    return connection.execute(
        text(f"SELECT COUNT(*) FROM `{table_name}`")
    ).scalar_one()


def get_active_audit_triggers(connection) -> list[str]:
    """Find audit triggers on normalized destination tables."""

    result = connection.execute(
        text("""
            SELECT DISTINCT EVENT_OBJECT_TABLE
            FROM information_schema.TRIGGERS
            WHERE TRIGGER_SCHEMA = DATABASE()
              AND EVENT_OBJECT_TABLE IN (
                  'categories',
                  'departments',
                  'customers',
                  'products',
                  'orders',
                  'shipping_details',
                  'order_items'
              )
        """)
    )

    return [row[0] for row in result.fetchall()]


def load_pipeline_data(
    engine: Engine,
    raw_df: pd.DataFrame,
    tables: dict[str, pd.DataFrame],
) -> dict[str, str]:
    """
    Safely load staging and normalized datasets.

    Existing complete datasets are verified and skipped.
    Partially populated databases are rejected.
    """

    expected_tables = set(NORMALIZED_TABLES)

    if set(tables) != expected_tables:
        raise ValueError(
            "Transformed datasets do not match expected table collection."
        )

    if raw_df.empty:
        raise ValueError("Source DataFrame is empty.")

    expected_counts = {
        STAGING_TABLE: len(raw_df),
        **{
            table_name: len(df)
            for table_name, df in tables.items()
        },
    }

    if any(count == 0 for count in expected_counts.values()):
        raise ValueError("One or more destination datasets are empty.")

    results = {}

    with engine.begin() as connection:

        # Inspect all destination tables before modifying anything.
        existing_counts = {
            table_name: get_table_count(connection, table_name)
            for table_name in expected_counts
        }

        # If every table already has the expected number of records,
        # preserve the existing database and skip the load.
        if existing_counts == expected_counts:
            logger.info(
                "Existing database contains expected row counts. "
                "No records were modified."
            )

            return {
                table: "SKIPPED - existing row count verified"
                for table in expected_counts
            }

        # Do not load into a partially populated database.
        if any(existing_counts.values()):
            raise RuntimeError(
                "Destination tables are already populated or partially "
                "populated. Bulk loading has been stopped to protect "
                "existing records."
            )

        # Audit triggers would create a large number of audit entries
        # during an initial normalized-table bulk load.
        active_triggers = get_active_audit_triggers(connection)

        if active_triggers:
            raise RuntimeError(
                "Initial normalized loading is blocked because audit "
                f"triggers are active on: {active_triggers}. "
                "Perform the initial load before creating audit triggers."
            )

        # 1. Load original source data into staging.
        logger.info("Loading %s records into staging.", len(raw_df))

        raw_df.to_sql(
            name=STAGING_TABLE,
            con=connection,
            if_exists="append",
            index=False,
            chunksize=5000,
            method="multi",
        )

        results[STAGING_TABLE] = "LOADED"

        # 2. Load normalized datasets in foreign-key-safe order.
        for table_name in NORMALIZED_TABLES:

            df = tables[table_name]

            logger.info(
                "Loading %s records into %s.",
                len(df),
                table_name,
            )

            # shipping_id is AUTO_INCREMENT and is intentionally omitted.
            df.to_sql(
                name=table_name,
                con=connection,
                if_exists="append",
                index=False,
                chunksize=5000,
                method="multi",
            )

            results[table_name] = "LOADED"

        # 3. Verify inserted row counts within the transaction.
        for table_name, expected_count in expected_counts.items():

            actual_count = get_table_count(
                connection,
                table_name,
            )

            if actual_count != expected_count:
                raise RuntimeError(
                    f"{table_name}: expected {expected_count} rows, "
                    f"found {actual_count}."
                )

    logger.info("ETL database loading completed successfully.")

    return results

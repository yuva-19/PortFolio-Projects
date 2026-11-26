
"""
SupplyChainIQ
Extract cleaned supply chain data from CSV.
"""

import logging

import pandas as pd

from supplychain.config import settings

logger = logging.getLogger(__name__)


def extract_source_data() -> pd.DataFrame:
    """
    Read the cleaned supply chain CSV into a DataFrame.
    """

    source_path = settings.SOURCE_CSV

    if not source_path.exists():
        raise FileNotFoundError(
            f"Source dataset not found: {source_path}"
        )

    logger.info("Extracting source data from %s", source_path)

    try:
        df = pd.read_csv(
            source_path,
            encoding=settings.CSV_ENCODING,
            low_memory=False,
        )

    except pd.errors.EmptyDataError as exc:
        raise ValueError("Source CSV is empty.") from exc

    if df.empty:
        raise ValueError("Extracted dataset contains no records.")

    if not df.columns.is_unique:
        raise ValueError("Source CSV contains duplicate column names.")

    logger.info(
        "Extraction completed: %s rows, %s columns",
        len(df),
        len(df.columns),
    )

    return df

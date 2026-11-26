
"""
SupplyChainIQ
Central configuration and project paths.
"""

import os
from pathlib import Path

from dotenv import load_dotenv

# Project root: SupplyChainIQ/
PROJECT_ROOT = Path(__file__).resolve().parents[2]

load_dotenv(PROJECT_ROOT / ".env")


class Settings:
    """Central application configuration."""

    # Project directories
    DATA_DIR = PROJECT_ROOT / "data"
    RAW_DATA_DIR = DATA_DIR / "raw"
    STAGING_DATA_DIR = DATA_DIR / "staging"
    PROCESSED_DATA_DIR = DATA_DIR / "processed"

    # Source dataset
    SOURCE_CSV = PROCESSED_DATA_DIR / "supply_chain_cleaned.csv"
    CSV_ENCODING = os.getenv("CSV_ENCODING", "utf-8")

    # MySQL configuration
    MYSQL_HOST = os.getenv("MYSQL_HOST", "localhost")
    MYSQL_PORT = int(os.getenv("MYSQL_PORT", "3306"))
    MYSQL_DATABASE = os.getenv("MYSQL_DATABASE", "supplychainiq")
    MYSQL_USER = os.getenv("MYSQL_USER", "")
    MYSQL_PASSWORD = os.getenv("MYSQL_PASSWORD", "")


settings = Settings()

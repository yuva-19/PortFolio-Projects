
"""
SupplyChainIQ
File: scripts/run_pipeline.py

Purpose:
    Execute the ETL pipeline and maintain persistent logs.
"""

import logging
import sys
from logging.handlers import RotatingFileHandler
from pathlib import Path

PROJECT_ROOT = Path(__file__).resolve().parents[1]
SRC_DIR = PROJECT_ROOT / "src"

sys.path.insert(0, str(SRC_DIR))

from supplychain.pipeline import run_pipeline


def configure_logging():
    """Configure console and rotating file logging."""

    log_dir = PROJECT_ROOT / "reports"
    log_dir.mkdir(parents=True, exist_ok=True)

    log_file = log_dir / "pipeline.log"

    formatter = logging.Formatter(
        fmt="%(asctime)s | %(levelname)s | %(name)s | %(message)s",
        datefmt="%Y-%m-%d %H:%M:%S",
    )

    # Console logging
    console_handler = logging.StreamHandler(sys.stdout)
    console_handler.setFormatter(formatter)

    # Persistent rotating file logging
    file_handler = RotatingFileHandler(
        log_file,
        maxBytes=5 * 1024 * 1024,
        backupCount=3,
        encoding="utf-8",
    )
    file_handler.setFormatter(formatter)

    logging.basicConfig(
        level=logging.INFO,
        handlers=[console_handler, file_handler],
        force=True,
    )


def main():
    """Execute the ETL pipeline."""

    configure_logging()

    logger = logging.getLogger(__name__)

    try:
        report = run_pipeline()

        print("\n" + "=" * 55)
        print("SUPPLYCHAINIQ ETL EXECUTION REPORT")
        print("=" * 55)

        print(f"Pipeline status : {report['status']}")
        print(f"Source rows     : {report['source_rows']:,}")
        print(f"Source columns  : {report['source_columns']}")
        print(f"Cleaned rows    : {report['cleaned_rows']:,}")
        print(f"Validation      : {report['validation']}")

        print("\nDatabase loading results:")

        for table_name, result in report["load_results"].items():
            print(f"{table_name:<20}: {result}")

        print("=" * 55)

        logger.info("Pipeline execution report generated.")

    except Exception:
        logger.exception("Pipeline execution failed.")
        sys.exit(1)


if __name__ == "__main__":
    main()

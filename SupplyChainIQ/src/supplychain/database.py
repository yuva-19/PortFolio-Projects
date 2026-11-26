
"""
SupplyChainIQ
MySQL database connectivity using SQLAlchemy.
"""

from sqlalchemy import create_engine, text
from sqlalchemy.engine import URL, Engine

from supplychain.config import settings


def get_engine() -> Engine:
    """
    Create a SQLAlchemy engine for MySQL.
    Credentials are loaded from environment variables.
    """

    if not settings.MYSQL_USER:
        raise ValueError("MYSQL_USER is missing from environment configuration.")

    if not settings.MYSQL_PASSWORD:
        raise ValueError("MYSQL_PASSWORD is missing from environment configuration.")

    connection_url = URL.create(
        drivername="mysql+pymysql",
        username=settings.MYSQL_USER,
        password=settings.MYSQL_PASSWORD,
        host=settings.MYSQL_HOST,
        port=settings.MYSQL_PORT,
        database=settings.MYSQL_DATABASE,
    )

    return create_engine(
        connection_url,
        pool_pre_ping=True,
        pool_recycle=3600,
        echo=False,
    )


def test_connection(engine: Engine) -> bool:
    """Check whether the MySQL database is reachable."""

    with engine.connect() as connection:
        result = connection.execute(text("SELECT DATABASE()")).scalar()

    if result != settings.MYSQL_DATABASE:
        raise RuntimeError(
            f"Connected to unexpected database: {result}"
        )

    return True

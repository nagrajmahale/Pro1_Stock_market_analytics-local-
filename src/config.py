# =====================================================
# File: src/config.py
# Purpose: Store common configuration paths and DB settings
# =====================================================

import os
from pathlib import Path

from dotenv import load_dotenv

# Load environment variables from .env file
load_dotenv()

# Root folder of the project
ROOT_DIR = Path(__file__).resolve().parents[1]

# Sample data folder used by the local pipeline
SAMPLE_DATA_DIR = ROOT_DIR / "data" / "sample"

# MySQL database settings
DB_HOST = os.getenv("DB_HOST", "localhost")
DB_PORT = int(os.getenv("DB_PORT", "3306"))
DB_USER = os.getenv("DB_USER", "root")
DB_PASSWORD = os.getenv("DB_PASSWORD", "")
DB_NAME = os.getenv("DB_NAME", "stock_market")


def get_database_url():
    """
    Create SQLAlchemy database URL.
    Example:
    mysql+pymysql://root:@localhost:3306/stock_market
    """
    return (
        f"mysql+pymysql://{DB_USER}:{DB_PASSWORD}"
        f"@{DB_HOST}:{DB_PORT}/{DB_NAME}"
    )
# =====================================================
# File: src/db.py
# Purpose: Create MySQL database engine
# =====================================================

from sqlalchemy import create_engine

from config import get_database_url


def get_engine():
    """
    Return SQLAlchemy engine for MySQL connection.
    """
    return create_engine(get_database_url())
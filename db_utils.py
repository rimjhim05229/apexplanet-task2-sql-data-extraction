from pathlib import Path
import pandas as pd
from sqlalchemy import create_engine, text

PROJECT_ROOT = Path(__file__).resolve().parents[1]
DB_PATH = PROJECT_ROOT / "data" / "database" / "superstore.db"
DATABASE_URL = f"sqlite:///{DB_PATH.as_posix()}"

def get_engine():
    """Return a SQLAlchemy engine for the project's SQLite database."""
    DB_PATH.parent.mkdir(parents=True, exist_ok=True)
    return create_engine(DATABASE_URL)

def run_query(query, params=None):
    """Run a SELECT query and return the result as a pandas DataFrame."""
    engine = get_engine()
    with engine.connect() as connection:
        return pd.read_sql_query(text(query), connection, params=params or {})

def execute_sql(query):
    """Execute a SQL statement such as CREATE VIEW or DROP VIEW."""
    engine = get_engine()
    with engine.begin() as connection:
        connection.execute(text(query))

def export_query(query, output_file):
    """Run a query and save its result as CSV."""
    result = run_query(query)
    output_path = Path(output_file)
    output_path.parent.mkdir(parents=True, exist_ok=True)
    result.to_csv(output_path, index=False)
    return output_path

import sqlite3
from pathlib import Path

DB_PATH = Path(__file__).parent.parent / "data" / "radar.db"  # radar/data/radar.db
SCHEMA = Path(__file__).parent / "schema.sql"  # radar/app/schema.sql


def init_db():
    """Create radar/data/ and the tables. Safe to run on every start."""
    DB_PATH.parent.mkdir(exist_ok=True)  # make radar/data/ if it's missing
    with sqlite3.connect(DB_PATH) as conn:
        conn.executescript(SCHEMA.read_text())  # run every CREATE in schema.sql

def db_ready():
    """True if the DB file exists and answers a query. Never creates the file."""
    try:
        # mode=ro = open read-only; a missing file raises instead of being created
        with sqlite3.connect(f"file:{DB_PATH}?mode=ro", uri=True) as conn:
            conn.execute("SELECT 1 FROM instruments LIMIT 1")  # table must exist
        return True
    except sqlite3.Error:
        return False
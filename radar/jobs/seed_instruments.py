import csv
import sqlite3
from pathlib import Path

from app.db import DB_PATH, init_db

SEED_FILE = Path(__file__).parent.parent / "seeds" / "instruments.csv"  # radar/seeds/instruments.csv

# ? = placeholder: sqlite3 fills in the values safely (never build SQL with f-strings)
INSERT_SQL = """
    INSERT INTO instruments (symbol, provider_symbol, name, exchange, currency, asset_type)
    VALUES (?, ?, ?, ?, ?, ?)
"""


def read_seed():
    """Read the CSV. Each row becomes a dict: {"symbol": "NVDA", "exchange": "NASDAQ", ...}."""
    with open(SEED_FILE, newline="") as f:
        return list(csv.DictReader(f))  # first line = column names


def insert_rows(rows):
    """Insert every CSV row into the instruments table."""
    init_db()  # make sure radar.db + tables exist, even if the API never started
    with sqlite3.connect(DB_PATH) as conn:  # with = commit at the end, rollback on error
        for row in rows:
            values = (row["symbol"], row["provider_symbol"], row["name"],
                      row["exchange"], row["currency"], row["asset_type"])
            conn.execute(INSERT_SQL, values)  # one row, values in the same order as the ?s
        count = conn.execute("SELECT COUNT(*) FROM instruments").fetchone()[0]
    return count


if __name__ == "__main__":  # runs only with: python -m jobs.seed_instruments
    rows = read_seed()
    print(f"{len(rows)} rows read from {SEED_FILE.name}")
    count = insert_rows(rows)
    print(f"instruments table now has {count} rows")
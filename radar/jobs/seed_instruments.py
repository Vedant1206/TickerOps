import csv
from pathlib import Path

SEED_FILE = Path(__file__).parent.parent / "seeds" / "instruments.csv"  # radar/seeds/instruments.csv


def read_seed():
    """Read the CSV. Each row becomes a dict: {"symbol": "NVDA", "exchange": "NASDAQ", ...}."""
    with open(SEED_FILE, newline="") as f:
        return list(csv.DictReader(f))  # first line = column names


if __name__ == "__main__":  # runs only with: python -m jobs.seed_instruments
    rows = read_seed()
    for row in rows:
        print(row["symbol"], row["provider_symbol"], row["exchange"], row["currency"], row["asset_type"])
    print(f"{len(rows)} rows read from {SEED_FILE.name}")
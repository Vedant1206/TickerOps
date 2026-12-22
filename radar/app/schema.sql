-- Radar database. Runs on every start: IF NOT EXISTS never wipes data.

-- One row per listing: NVDA (US, USD) and NVDA CDR (CAD) are two rows.
CREATE TABLE IF NOT EXISTS instruments (
    id                       INTEGER PRIMARY KEY,
    symbol                   TEXT NOT NULL,               -- clean name: NVDA, VIX
    provider_symbol          TEXT NOT NULL,               -- what the data source calls it: ^VIX, XUU.TO
    name                     TEXT,
    exchange                 TEXT,
    currency                 TEXT NOT NULL,               -- USD / CAD
    asset_type               TEXT NOT NULL CHECK (asset_type IN ('stock', 'etf', 'index', 'cdr')),
    underlying_instrument_id INTEGER REFERENCES instruments(id),  -- a CDR points to its US stock
    active                   INTEGER NOT NULL DEFAULT 1   -- 1 = tracked, 0 = ignored
);

-- Daily prices. Never overwritten: a correction is a new row with a newer ingested_at.
CREATE TABLE IF NOT EXISTS prices_daily (
    id            INTEGER PRIMARY KEY,
    instrument_id INTEGER NOT NULL REFERENCES instruments(id),
    date          TEXT NOT NULL,                          -- the trading day, e.g. 2026-12-19
    open          REAL,
    high          REAL,
    low           REAL,
    close         REAL NOT NULL,                          -- raw close (P/L, distance to levels)
    adj_close     REAL,                                   -- split/dividend adjusted (indicators)
    volume        INTEGER,
    source        TEXT NOT NULL,                          -- yfinance, stooq
    ingested_at   TEXT NOT NULL                           -- when Radar saved this row
);
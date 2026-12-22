from contextlib import asynccontextmanager

from fastapi import FastAPI

from app.db import init_db


@asynccontextmanager
async def lifespan(app: FastAPI):
    init_db()  # runs once when Radar starts: make sure the DB + tables exist
    yield  # Radar serves requests here


app = FastAPI(title="Radar", lifespan=lifespan)  # the Radar API


@app.get("/health")  # "is Radar running?" — no DB, no internet, always fast
def health():
    return {"status": "ok", "service": "radar"}
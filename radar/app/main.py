from fastapi import FastAPI

app = FastAPI(title="Radar")  # the Radar API


@app.get("/health")  # "is Radar running?" — no DB, no internet, always fast
def health():
    return {"status": "ok", "service": "radar"}
"""Sample app deployed by the pipeline: a tiny FastAPI service.

Endpoints:
    GET /        -> service info
    GET /health  -> liveness probe used by the pipeline validation step
"""
import os

from fastapi import FastAPI

app = FastAPI(title="multistage-demo")
ENVIRONMENT = os.environ.get("ENVIRONMENT", "dev")


@app.get("/")
def root():
    return {"service": "multistage-demo", "environment": ENVIRONMENT}


@app.get("/health")
def health():
    return {"status": "ok", "environment": ENVIRONMENT}

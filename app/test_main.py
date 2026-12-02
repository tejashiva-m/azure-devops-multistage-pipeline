from fastapi.testclient import TestClient

from main import app

client = TestClient(app)


def test_root_returns_service_and_environment():
    resp = client.get("/")
    assert resp.status_code == 200
    assert resp.json()["service"] == "multistage-demo"


def test_health_returns_ok():
    resp = client.get("/health")
    assert resp.status_code == 200
    assert resp.json()["status"] == "ok"

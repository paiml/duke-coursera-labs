from fastapi.testclient import TestClient

from main import app

client = TestClient(app)


def test_add():
    assert client.get("/add/2/2").json() == {"total": 4}

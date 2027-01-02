from fastapi.testclient import TestClient

from app import app

client = TestClient(app)


def test_health():
    assert client.get("/health").json() == {"status": "ok"}


def test_stop_words_are_left_out():
    answer = client.get("/keywords", params={"text": "The cat is on the mat."})
    assert answer.json() == {"keywords": ["cat", "mat"]}

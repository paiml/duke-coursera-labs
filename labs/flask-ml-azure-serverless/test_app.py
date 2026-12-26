"""Tests for the prediction service."""

import pytest

import app as service
import train

HOUSE = {
    "CHAS": {"0": 0},
    "RM": {"0": 6.575},
    "TAX": {"0": 296.0},
    "PTRATIO": {"0": 15.3},
    "LSTAT": {"0": 4.98},
}


@pytest.fixture(name="client")
def fixture_client(tmp_path, monkeypatch):
    """A client whose model is trained in a temporary folder."""
    model = tmp_path / "model.joblib"
    train.train(model=model)
    monkeypatch.setattr(service, "MODEL", model)
    return service.app.test_client()


def test_prediction_is_a_price(client):
    """The answer is one number near the real price of 24."""
    answer = client.post("/predict", json=HOUSE).get_json()["prediction"]
    assert len(answer) == 1
    assert 20 < answer[0] < 32


def test_prediction_changes_with_the_input(client):
    """A larger house costs more."""
    small = client.post("/predict", json=HOUSE).get_json()["prediction"][0]
    large = client.post("/predict", json={**HOUSE, "RM": {"0": 8.5}}).get_json()["prediction"][0]
    assert large > small

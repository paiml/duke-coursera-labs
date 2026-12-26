"""Falsifiers of contracts/prediction-service-v1.yaml."""

import json
import re

import pytest
from conftest import LABS

LAB = "flask-ml-azure-serverless"


@pytest.fixture(name="house")
def fixture_house():
    """The house that make_predict.sh sends."""
    script = (LABS / LAB / "make_predict.sh").read_text(encoding="utf-8")
    return json.loads(re.search(r"--data '(.*?)'", script, re.S).group(1))


@pytest.fixture(name="service")
def fixture_service(load, tmp_path, monkeypatch):
    """The app with a model that was trained just now in a temporary folder."""
    app = load(LAB, "app")
    model = tmp_path / "model.joblib"
    __import__("train").train(model=model)
    monkeypatch.setattr(app, "MODEL", model)
    return app


def price(service, house):
    """Ask for one price."""
    return service.app.test_client().post("/predict", json=house).get_json()["prediction"][0]


def test_falsify_prd_001_the_input_changes_the_price(service, house):
    """Each strong feature moves the price. The old app gave each house the same one."""
    first = price(service, house)
    assert price(service, {**house, "RM": {"0": 8.5}}) > first
    assert price(service, {**house, "LSTAT": {"0": 30.0}}) < first


def test_falsify_prd_002_same_data_same_price(service, house, load, tmp_path, monkeypatch):
    """Two trainings give the same model."""
    first = price(service, house)
    app = load(LAB, "app")
    __import__("train").train(model=tmp_path / "second.joblib")
    monkeypatch.setattr(app, "MODEL", tmp_path / "second.joblib")
    assert price(app, house) == first


def test_falsify_prd_003_a_bad_request_is_refused(service, house):
    """A missing feature is named with status 400. No model gives status 503."""
    client = service.app.test_client()
    house.pop("RM")
    answer = client.post("/predict", json=house)
    assert answer.status_code == 400 and "RM" in answer.get_json()["error"]
    assert client.post("/predict", data="not json").status_code == 400
    service.MODEL.unlink()
    assert client.post("/predict", json=house).status_code == 503


def test_falsify_prd_004_an_extra_column_does_not_matter(service, house):
    """The course video still sends column B. The service ignores it."""
    assert price(service, {**house, "B": {"0": 396.9}}) == price(service, house)


def test_home(service):
    """The home page answers."""
    assert service.app.test_client().get("/").status_code == 200

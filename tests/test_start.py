"""Each lab starts the way its Makefile starts it."""

import re
import runpy
import sys

import flask
import mlflow
import pytest
from conftest import LABS

SERVICES = ["flask-change-microservice", "docker-flask-locust", "flask-ml-azure-serverless"]


@pytest.fixture(name="start")
def fixture_start(load, monkeypatch):
    """Return start(lab, file, *arguments): run one file as a program."""
    del load  # only for its cleanup of loaded modules

    def start(folder, file, *arguments):
        path = LABS / folder / file
        monkeypatch.syspath_prepend(str(path.parent))
        monkeypatch.setattr(sys, "argv", [str(path), *arguments])
        return runpy.run_path(str(path), run_name="__main__")

    return start


@pytest.mark.parametrize("folder", SERVICES)
def test_falsify_lod_002_services_listen_where_the_lab_text_says(start, monkeypatch, folder):
    """Port 5000, and never a debugger that other machines can reach."""
    seen = {}
    monkeypatch.setattr(flask.Flask, "run", lambda _self, **options: seen.update(options))
    start(folder, "app.py")
    assert seen["port"] == 5000
    assert seen["host"] == "127.0.0.1" or not seen.get("debug")


@pytest.mark.parametrize(
    "folder,file,arguments",
    [
        ("python-click-cli-cookbook", "app.py", ["--amount", "1.34"]),
        ("python-data-engineering-cookbook", "csvcli.py", ["listfuncs"]),
        (
            "mlflow-project/exploratory",
            "validate.py",
            ["false", "5", str(LABS / "mlflow-project/exploratory/carriage.csv")],
        ),
    ],
)
def test_tools_end_with_zero(start, folder, file, arguments):
    """The command from the lab text succeeds."""
    with pytest.raises(SystemExit) as stop:
        start(folder, file, *arguments)
    assert stop.value.code == 0


def test_training_saves_the_model(start, monkeypatch, capsys):
    """python3 train.py writes one file."""
    saved = []
    monkeypatch.setattr("joblib.dump", lambda _model, path: saved.append(path))
    start("flask-ml-azure-serverless", "train.py")
    assert [path.name for path in saved] == ["boston_housing_prediction.joblib"]
    assert "Saved" in capsys.readouterr().out


def test_register_prints_the_version(start, monkeypatch, tmp_path, capsys):
    """python3 register/register_model.py says which version is the champion."""
    monkeypatch.chdir(tmp_path)
    monkeypatch.setenv("MLFLOW_TRACKING_URI", f"sqlite:///{tmp_path}/start.db")
    start("mlflow-project/register", "register_model.py")
    mlflow.end_run()
    assert re.search(r"^version 1$", capsys.readouterr().out, re.M)

"""Falsifiers of contracts/dataset-check-v1.yaml, and the registry step."""

import re

import mlflow
import pandas as pd
import pytest
from click.testing import CliRunner
from conftest import LABS

LAB = LABS / "mlflow-project"
CARRIAGE = str(LAB / "exploratory" / "carriage.csv")


@pytest.fixture(name="store", autouse=True)
def fixture_store(tmp_path, monkeypatch):
    """Keep runs and models in a temporary folder."""
    monkeypatch.chdir(tmp_path)
    uri = f"sqlite:///{tmp_path}/mlflow.db"
    mlflow.set_tracking_uri(uri)
    yield uri
    mlflow.end_run()


def check(load, *arguments):
    """Run the check on a CSV file."""
    return CliRunner().invoke(load("mlflow-project/exploratory", "validate").main, list(arguments))


def test_falsify_dat_001_each_planted_defect_is_found(load):
    """The sample file has one defect of each kind."""
    validate = load("mlflow-project/exploratory", "validate")
    frame = pd.read_csv(CARRIAGE)
    assert validate.empty_columns(frame) == ["grape"]
    assert validate.unnamed_columns(frame) == ["Unnamed: 0"]
    assert validate.line_breaks(frame) == [(0, "notes")]


def test_falsify_dat_002_a_clean_file_has_no_defect(load, tmp_path):
    """No false alarm."""
    clean = tmp_path / "clean.csv"
    clean.write_text("a,b\n1,x\n2,y\n", encoding="utf-8")
    result = check(load, "true", "0", str(clean))
    assert result.exit_code == 0 and "0 problem(s)" in result.output


def test_falsify_dat_003_the_limit_is_a_gate(load):
    """Three defects pass with a limit of 3 and fail with a limit of 2."""
    assert check(load, "true", "3", CARRIAGE).exit_code == 0
    assert mlflow.search_runs()["metrics.line_breaks"].iloc[0] == 1
    mlflow.end_run()
    result = check(load, "false", "2", CARRIAGE)
    assert result.exit_code == 1 and "More than 2" in result.output


def test_falsify_dat_004_the_project_file_matches_the_command(load):
    """MLproject passes the arguments in the order that validate.py reads them."""
    command = re.search(
        r'command: "(.*)"', (LAB / "exploratory" / "MLproject").read_text("utf-8")
    ).group(1)
    names = [p.name for p in load("mlflow-project/exploratory", "validate").main.params]
    assert re.findall(r"{(\w+)}", command) == names


def test_register(load, store):
    """The registered champion loads and rates a wine."""
    module = load("mlflow-project/register", "register_model")
    version = module.register(store)
    model = mlflow.pyfunc.load_model(f"models:/{module.NAME}@{module.ALIAS}")
    wine = pd.DataFrame([["Burgundy, France", "White Wine"]], columns=module.FEATURES)
    assert int(version) == 1
    assert 80 < model.predict(wine)[0] < 100

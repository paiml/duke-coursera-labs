"""Falsifiers of contracts/change-v1.yaml, for both labs that make change."""

import ast

import pytest
from click.testing import CliRunner
from conftest import LABS

VALUE = {"quarters": 25, "dimes": 10, "nickels": 5, "pennies": 1}
BOTH = ["flask-change-microservice", "python-click-cli-cookbook"]


def pairs(result):
    """Flatten [{5: 'quarters'}] to [(5, 'quarters')]."""
    return [pair for coin in result for pair in coin.items()]


@pytest.mark.parametrize("folder", BOTH)
def test_falsify_chg_001_every_cent_is_kept(load, folder):
    """All amounts from 0.00 to 100.00 add up again."""
    change = load(folder, "app").change
    for cents in range(10001):
        assert sum(n * VALUE[name] for n, name in pairs(change(cents / 100))) == cents


@pytest.mark.parametrize("folder", BOTH)
def test_falsify_chg_002_fewest_coins(load, folder):
    """No other set of coins is smaller."""
    change = load(folder, "app").change
    best = [0]
    for cents in range(1, 400):
        best.append(1 + min(best[cents - v] for v in VALUE.values() if v <= cents))
        assert sum(n for n, _ in pairs(change(cents / 100))) == best[cents]


@pytest.mark.parametrize("folder", BOTH)
def test_falsify_chg_003_no_empty_coin(load, folder):
    """A coin that is not used is not listed."""
    change = load(folder, "app").change
    assert change(0) == []
    assert all(n > 0 for cents in range(400) for n, _ in pairs(change(cents / 100)))


def test_falsify_chg_004_the_starter_fails_and_the_repair_passes(load):
    """The test that learners repair is red, and green with the right coin."""
    change = load(BOTH[0], "app").change
    text = (LABS / BOTH[0] / "test_app.py").read_text(encoding="utf-8")
    assert "test_change" in {n.name for n in ast.walk(ast.parse(text)) if hasattr(n, "name")}
    assert [{5: "dimes"}, {1: "nickels"}, {4: "pennies"}] != change(1.34)
    assert '{5: "dimes"}' in text
    assert [{5: "quarters"}, {1: "nickels"}, {4: "pennies"}] == change(1.34)


def test_routes(load):
    """The service greets and makes change; one digit of cents means cents."""
    client = load(BOTH[0], "app").app.test_client()
    assert "/change" in client.get("/").text
    assert client.get("/change/1/34").get_json() == [
        {"5": "quarters"},
        {"1": "nickels"},
        {"4": "pennies"},
    ]
    assert client.get("/change/1/5").get_json() == [{"4": "quarters"}, {"1": "nickels"}]
    assert client.get("/change/one/5").status_code == 404


def test_command(load):
    """The tool prints one line per coin and refuses what is not money."""
    command = load(BOTH[1], "app").make_change
    result = CliRunner().invoke(command, ["--amount", "1.34"])
    assert result.output.split() == "Change for 1.34: quarters: 5 nickels: 1 pennies: 4".split()
    assert CliRunner().invoke(command, ["--amount", "-1"]).exit_code == 2
    assert CliRunner().invoke(command, ["--amount", "abc"]).exit_code == 2

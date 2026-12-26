"""Falsifiers of contracts/csv-groupby-v1.yaml."""

import statistics

import pandas as pd
import pytest
from click.testing import CliRunner
from conftest import LABS

LAB = "python-data-engineering-cookbook"
NBA = str(LABS / LAB / "ext" / "nba-2017.csv")
CASES = [("npsum", sum), ("npmedian", statistics.median)]


@pytest.mark.parametrize("name,oracle", CASES)
def test_falsify_csv_001_each_group_matches_plain_python(load, name, oracle):
    """The tool agrees with a computation that does not use pandas groupby."""
    csvops, utils = load(LAB, "nlib.csvops"), load(LAB, "nlib.utils")
    actual = csvops.group_by_operations(NBA, "AGE", "SALARY_MILLIONS", utils.plugins_map()[name])
    rows = pd.read_csv(NBA)[["AGE", "SALARY_MILLIONS"]].dropna().values.tolist()
    groups = {}
    for age, salary in rows:
        groups.setdefault(age, []).append(salary)
    assert set(actual.index) == set(groups)
    for age, salaries in groups.items():
        assert actual[age] == pytest.approx(oracle(salaries))


def test_falsify_csv_002_only_functions_are_listed(load):
    """The numpy module is not a function, so it is not on the list."""
    assert load(LAB, "nlib.utils").appliable_functions() == ["npmedian", "npsum"]


def run(load, *arguments):
    """Run the command line tool."""
    return CliRunner().invoke(load(LAB, "csvcli").cli, list(arguments))


def test_falsify_csv_003_bad_input_is_refused_by_name(load):
    """A missing option, an unknown function and an unknown column each stop the tool."""
    good = {"--file": NBA, "--groupby": "AGE", "--applyname": "SALARY_MILLIONS", "--func": "npsum"}
    for option in good:
        rest = [part for pair in good.items() if pair[0] != option for part in pair]
        result = run(load, "cvsops", *rest)
        assert result.exit_code == 2 and option in result.output
    for option, value in (("--groupby", "HEIGHT"), ("--func", "numpy")):
        result = run(load, "cvsops", *[p for pair in {**good, option: value}.items() for p in pair])
        assert result.exit_code != 0 and value in result.output


def test_commands(load):
    """The commands from the lab text work."""
    assert run(load, "listfuncs").output == "Appliable Functions: ['npmedian', 'npsum']\n"
    assert run(load, "--version").output == "csvcli.py, version 0.1\n"
    result = run(
        load,
        "cvsops",
        "--file",
        NBA,
        "--groupby",
        "AGE",
        "--applyname",
        "SALARY_MILLIONS",
        "--func",
        "npmedian",
    )
    assert "19     3.075" in result.output


def test_sum(load):
    """The library keeps its shortcut for sums."""
    csvops = load(LAB, "nlib.csvops")
    data = LABS / LAB / "ext" / "input.csv"
    assert csvops.list_csv_column_names(data) == ["first_name", "last_name", "count"]
    assert csvops.aggregate_column_name(data, "first_name", "count")["kristen"] == 17

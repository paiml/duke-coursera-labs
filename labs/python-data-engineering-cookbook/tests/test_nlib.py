"""Tests for the library."""

from pathlib import Path

from nlib import csvops

EXT = Path(__file__).resolve().parent.parent / "ext"


def test_list_csv_column_names():
    """The column names come in file order."""
    assert csvops.list_csv_column_names(EXT / "input.csv") == ["first_name", "last_name", "count"]


def test_aggregate_column_name():
    """Each first name has its sum."""
    actual = csvops.aggregate_column_name(EXT / "input.csv", "first_name", "count")
    assert actual.to_dict() == {"john": 22, "kristen": 17, "piers": 10, "sam": 15}

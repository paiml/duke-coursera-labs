"""Tests for the change tool."""

from click.testing import CliRunner

from app import change, make_change


def test_change():
    """1.34 is 5 quarters, 1 nickel and 4 pennies."""
    assert [{5: "quarters"}, {1: "nickels"}, {4: "pennies"}] == change(1.34)


def test_command_line():
    """The tool prints one line per coin."""
    result = CliRunner().invoke(make_change, ["--amount", "1.34"])
    assert result.exit_code == 0
    assert "quarters: 5" in result.output

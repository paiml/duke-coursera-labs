"""The test in this file is wrong on purpose. Your task is to repair it."""

from app import change


def test_change():
    """1.34 is 5 quarters, 1 nickel and 4 pennies."""
    assert [{5: "dimes"}, {1: "nickels"}, {4: "pennies"}] == change(1.34)

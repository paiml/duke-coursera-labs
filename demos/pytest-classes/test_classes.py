"""Test classes: pytest collects a class named Test* with no __init__."""
import pytest


class TestStack:
    def setup_method(self):
        print("\n  setup_method")
        self.stack = ["first"]

    def teardown_method(self):
        print("\n  teardown_method")

    def test_push(self):
        self.stack.append("second")
        assert len(self.stack) == 2

    def test_starts_with_one_item(self):
        assert self.stack == ["first"]


class TestReport:
    @pytest.fixture
    def report(self, tmp_path):
        path = tmp_path / "report.txt"
        path.write_text("one\ntwo\n")
        print("\n  fixture: before")
        yield path
        print("\n  fixture: after")

    def test_has_two_lines(self, report):
        assert len(report.read_text().splitlines()) == 2

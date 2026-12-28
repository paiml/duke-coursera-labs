from click.testing import CliRunner

from calc import cli


def run(*args):
    return CliRunner().invoke(cli, args).output.strip()


def test_add():
    assert run("add", "2", "2") == "4"


def test_subtract():
    assert run("subtract", "6", "2") == "4"

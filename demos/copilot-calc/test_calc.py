from click.testing import CliRunner

from calc import cli


def test_add():
    runner = CliRunner()
    result = runner.invoke(cli, ["add", "2", "2"])
    assert result.exit_code == 0
    assert result.output == "4\n"


def test_subtract():
    runner = CliRunner()
    result = runner.invoke(cli, ["subtract", "6", "2"])
    assert result.exit_code == 0
    assert result.output == "4\n"

"""Falsifiers of contracts/readme-root.yaml: the README gate can fail."""

import subprocess
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parent.parent
README = (ROOT / "README.md").read_text(encoding="utf-8")
UNRUN = "duke-labs-never-run --planted"


def judge(tmp_path, text):
    """Run pv-readme on one version of the README."""
    planted = tmp_path / "README.md"
    planted.write_text(text, encoding="utf-8")
    command = ["pv-readme", "--check", "--readme", str(planted), "--contracts", "contracts"]
    result = subprocess.run(command, cwd=ROOT, capture_output=True, text=True, check=False)
    return result.returncode, result.stdout + result.stderr


def test_the_readme_conforms(tmp_path):
    """The committed file passes."""
    assert judge(tmp_path, README)[0] == 0


def test_falsify_rdm_001_a_command_that_ci_does_not_run_is_refused(tmp_path):
    """A bash fence is a claim, a text fence is not."""
    code, message = judge(tmp_path, f"{README}\n```bash\n{UNRUN}\n```\n")
    assert code == 1 and UNRUN in message
    assert judge(tmp_path, f"{README}\n```text\n{UNRUN}\n```\n")[0] == 0


@pytest.mark.parametrize(
    "old,new",
    [
        ("kind: library\n", ""),
        ("entrypoints: [labs, notebooks, lessons, Makefile]", "entrypoints: [absent.sh]"),
        ("contract_count: 12", "contract_count: 99999"),
    ],
)
def test_falsify_rdm_002_a_false_fact_is_refused(tmp_path, old, new):
    """No kind, a missing entry point, or a wrong count stops the gate."""
    assert old in README
    assert judge(tmp_path, README.replace(old, new))[0] == 1

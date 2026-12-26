"""The two deploy scripts stay in their folder and do nothing twice."""

import importlib.util
import json
import subprocess
from pathlib import Path

import pytest

SCRIPT = Path(__file__).resolve().parent.parent / "scripts" / "deploy.sh"


@pytest.mark.parametrize(
    "arguments",
    [("v1.0.0", "../x"), ("v1..0", "app"), ("v1", "/etc"), ("v1", "a b"), ("v1", "app", "../x")],
)
def test_a_path_that_leaves_the_folder_is_refused(tmp_path, arguments):
    """The script stops before it downloads or moves anything."""
    command = ["sh", str(SCRIPT), *arguments]
    result = subprocess.run(
        command, env={"HOME": str(tmp_path), "PATH": "/usr/bin:/bin"}, check=False
    )
    assert result.returncode == 2
    assert not list(tmp_path.iterdir())


@pytest.fixture(name="jupyter")
def fixture_jupyter(monkeypatch):
    """The script for Jupyter, without the run of the notebooks."""
    spec = importlib.util.spec_from_file_location(
        "deploy_jupyter", SCRIPT.parent / "deploy_jupyter.py"
    )
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    monkeypatch.setattr(module, "walk", lambda folder: None)
    return module


def test_a_notebook_lab_gets_its_files_and_a_version(jupyter, tmp_path):
    """Files that are not part of the lab stay as they are."""
    (tmp_path / "mine.txt").write_text("mine", encoding="utf-8")
    jupyter.main(["notebooks", "pandas-challenge"], str(tmp_path))
    names = {path.name for path in tmp_path.iterdir()}
    data = {"expectancy.csv", "happiness-2021.csv"}
    assert names == {"mine.txt", "VERSION", "quality_life.ipynb"} | data


def test_a_patch_meets_the_commit_that_it_is_made_for(jupyter, tmp_path, monkeypatch):
    """An older or changed folder is restored first. A second deployment changes nothing."""
    release, upstream = tmp_path / "release", tmp_path / "upstream"
    (release / "patches").mkdir(parents=True)
    upstream.mkdir()

    def git(*words):
        who = ["-c", "user.name=t", "-c", "user.email=t@example.com"]
        done = subprocess.run(
            ["git", *who, *words], cwd=upstream, check=True, stdout=subprocess.PIPE
        )
        return done.stdout.decode().strip()

    git("init", "-q")
    for text in ("older", "old"):
        (upstream / "f.txt").write_text(text + "\n", encoding="utf-8")
        git("add", "f.txt")
        git("commit", "-q", "-m", text)
    change = "--- a/f.txt\n+++ b/f.txt\n@@ -1 +1 @@\n-old\n+new\n"
    (release / "patches" / "lab.patch").write_text(change, encoding="utf-8")
    pins = "lab someone {}\n".format(git("rev-parse", "HEAD"))
    (release / "patches" / "pins.txt").write_text(pins, encoding="utf-8")
    monkeypatch.setattr(jupyter, "RELEASE", str(release))
    lab = tmp_path / "work" / "lab"
    git("clone", "-q", str(upstream), str(lab))
    subprocess.run(["git", "checkout", "-q", "HEAD~1"], cwd=lab, check=True)
    for _ in range(2):
        jupyter.main(["patches", "lab"], str(tmp_path / "work"))
        assert (lab / "f.txt").read_text(encoding="utf-8") == "new\n"


@pytest.mark.parametrize("arguments", [[], ["notebooks"], ["x", "y"], ["notebooks", "../labs"]])
def test_wrong_words_stop_the_jupyter_script(jupyter, arguments, tmp_path):
    """Nothing is written."""
    with pytest.raises(SystemExit):
        jupyter.main(arguments, str(tmp_path))
    assert not list(tmp_path.iterdir())


def test_only_unplanned_errors_are_reported(jupyter):
    """A cell with the tag may raise."""
    error = [{"output_type": "error", "ename": "KeyError"}]
    planned = {"metadata": {"tags": ["raises-exception"]}, "outputs": error}
    notebook = json.loads(json.dumps({"cells": [planned, {"metadata": {}, "outputs": error}]}))
    assert list(jupyter.unplanned(notebook)) == [(1, "KeyError")]

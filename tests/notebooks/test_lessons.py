"""The lesson folders of the Python courses, and the patches for two upstream repositories."""

import io
import re
import shutil
import subprocess
import sys
import tarfile
import zipfile

import pytest
from test_notebooks import CHECKS, RAISES, ROOT, download, errors, patient, read, run

LESSONS = ROOT / "lessons"
NOTEBOOKS = sorted(str(path.relative_to(LESSONS)) for path in LESSONS.rglob("*.ipynb"))
PINS = dict(
    (line.split()[0], line.split()[1:])
    for line in (ROOT / "patches" / "pins.txt").read_text(encoding="utf-8").splitlines()
)
# These tests fail on purpose: the lab asks the learner to repair them.
RED_ON_PURPOSE = {
    "lesson1/examples/test_examples.py::test_fails",
    "lesson2/plain-asserts/test_long_dictionaries.py::test_long_dictionaries",
    "lesson2/plain-asserts/test_long_lists.py::test_long_lists",
    "lesson2/plain-asserts/test_long_strings.py::test_long_string",
    "lesson2/deciding/test_classes.py::TestStrToInt::test_rounds_down",
    "lesson2/deciding/test_classes.py::TestStrToInt::test_round_down_lesser_half",
    "lesson2/test-classes/test_classes.py::TestStrToInt::test_rounds_down",
    "lesson2/test-classes/test_classes.py::TestStrToInt::test_round_down_lesser_half",
    "lesson3/test_failure_output.py::test_str_to_int_fails",
}


def pytest_in(folder, *arguments):
    """Run pytest the way a learner does: in the folder, with no settings from here."""
    command = [sys.executable, "-m", "pytest", "-q", "-rA", "--tb=no", *arguments]
    result = subprocess.run(
        command, cwd=str(folder), stdout=subprocess.PIPE, stderr=subprocess.STDOUT, check=False
    )
    return result.stdout.decode()


def upstream(name, tmp_path):
    """The code of an upstream repository at a pinned commit, with our patch."""
    owner, commit = PINS[name]
    url = "https://codeload.github.com/{}/{}/tar.gz/{}".format(owner, name, commit)
    packed = patient(lambda: download(url))
    tarfile.open(fileobj=io.BytesIO(packed)).extractall(str(tmp_path))
    folder = tmp_path / (name + "-" + commit)
    patch = str(ROOT / "patches" / (name + ".patch"))
    subprocess.run(["git", "apply", patch], cwd=str(folder), check=True)
    return folder


def walk(folder, name):
    """Run one lesson and ask for its facts. A cell raises if, and only if, it has the tag."""
    check = CHECKS / "lessons" / (name[: -len(".ipynb")] + ".py")
    facts = check.read_text(encoding="utf-8") if check.exists() else ""
    for cell in run(read(folder, name), folder, facts).cells:
        if cell.cell_type == "code" and cell.source.strip():
            assert cell.execution_count
            assert bool(errors(cell)) == (RAISES in cell.metadata.get("tags", [])), cell.source


@pytest.mark.parametrize("name", NOTEBOOKS)
def test_falsify_lsn_001_each_lesson_runs(name, tmp_path):
    """A learner opens the folder and runs the notebook from the first cell to the last."""
    folder = tmp_path / "lesson"
    shutil.copytree(str((LESSONS / name).parent), str(folder))
    walk(folder, (LESSONS / name).name)


def test_falsify_lsn_002_only_the_planned_tests_are_red(tmp_path):
    """The exercises on failures fail, and nothing else does."""
    source = tmp_path / "notebooks"
    shutil.copytree(str(LESSONS / "python-testing" / "notebooks"), str(source))
    red, green = set(), 0
    for folder in sorted({path.parent for path in source.rglob("test_*.py")}):
        output = pytest_in(folder)
        assert "Warning" not in output and "ERROR" not in output, output
        inside = folder.relative_to(source)
        red |= {str(inside / name) for name in re.findall(r"^FAILED (\S+)", output, re.M)}
        green += len(re.findall(r"^PASSED ", output, re.M))
    assert red == RED_ON_PURPOSE and green == 13


def test_falsify_lsn_003_the_command_line_project_installs_and_is_tested(tmp_path):
    """pip could not read pyproject.toml, so neither pip nor pytest worked."""
    folder = upstream("python-cli", tmp_path)
    wheel = [sys.executable, "-m", "pip", "wheel", "-q", "--no-deps", "-w", str(tmp_path), "."]
    subprocess.run(wheel, cwd=str(folder), check=True)
    (wheel,) = tmp_path.glob("demo_csv_linter-0.0.1-*.whl")
    assert "csv_linter/main.py" in zipfile.ZipFile(str(wheel)).namelist(), "an empty package"
    output = pytest_in(folder)
    assert "5 passed" in output, output


def test_falsify_lsn_004_the_decorator_lesson_has_a_solution(tmp_path):
    """The notebook was empty. The self-check says Good only for the solution."""
    folder = upstream("python-functions-and-classes", tmp_path) / "notebooks" / "lesson3"
    solution = (CHECKS / "solutions" / "count-calls.py").read_text(encoding="utf-8")
    judged = []
    for answer in (None, solution):
        last = run(read(folder, "decorators.ipynb"), folder, solution=answer).cells[-1]
        judged.append("".join(out.get("text", "") for out in last.outputs))
    assert "Good" not in judged[0] and "Good" in judged[1], judged


@pytest.mark.parametrize("name", ["mapping-data", "python-scripting", "scrapy-xpath"])
def test_falsify_lsn_005_the_scripting_course_runs(name, tmp_path):
    """The three folders of the scripting course, with their patches."""
    folder = upstream(name, tmp_path)
    notebooks = sorted(path.name for path in folder.glob("*.ipynb"))
    assert len(notebooks) >= 2
    for notebook in notebooks:
        walk(folder, notebook)

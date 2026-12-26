"""Run each notebook the way a learner does: a new kernel, from the first cell to the last.

After the last cell, the file with the same name in checks/ asks for facts about the result.
A solution in checks/solutions/ takes the place of the cells that start with "# Your turn".
"""

import copy as copies
import json
import re
import shutil
import time
import urllib.error
import urllib.request
from hashlib import sha256
from pathlib import Path

import nbformat
import pytest
from nbclient import NotebookClient
from nbclient.exceptions import CellExecutionError

ROOT = Path(__file__).resolve().parents[2]
LABS = ROOT / "notebooks"
CHECKS = ROOT / "checks"
DATA = json.loads((CHECKS / "data.json").read_text(encoding="utf-8"))
PYTHON_LABS = sorted(path.stem for path in CHECKS.glob("*.py"))
SOLVED_LABS = sorted(
    path.stem for path in (CHECKS / "solutions").glob("*.py") if (LABS / path.stem).is_dir()
)
EXERCISES = sorted(
    str(path.relative_to(CHECKS / "solutions"))[: -len(".py")]
    for path in (CHECKS / "solutions").glob("*/*.py")
)
RAISES = "raises-exception"
# The server is busy. A 404 or a wrong result is a real fault, so it is not in here.
BUSY = re.compile(r"HTTP Error (429|50[0234])")
WAITS = (5, 20, 60)


def patient(action, waits=WAITS):
    """Do it again after a pause, but only when the server of the data is busy."""
    for wait in waits:
        try:
            return action()
        except (urllib.error.HTTPError, CellExecutionError) as error:
            if not BUSY.search(str(error)):
                raise
        time.sleep(wait)
    return action()


def download(url):
    """The bytes at an address."""
    with urllib.request.urlopen(url, timeout=120) as response:
        return response.read()


def read(folder, name="*.ipynb"):
    """The one notebook of a lab, or the one with this name."""
    (path,) = Path(folder).glob(name)
    return nbformat.read(str(path), as_version=4)


def fetch(lab, folder):
    """Data sets that are too large for git, each checked against its sha256."""
    for name, (url, digest) in DATA.get(lab, {}).items():
        kept = ROOT / ".data" / digest
        if not kept.exists():
            kept.parent.mkdir(exist_ok=True)
            kept.write_bytes(patient(lambda url=url: download(url)))
        assert sha256(kept.read_bytes()).hexdigest() == digest, name
        shutil.copy(str(kept), str(folder / name))


def run(notebook, folder, check="", solution=None, forgive=False):
    """Execute all cells, then the check. Return the executed notebook."""
    if solution is not None:
        parts = iter(solution.split("# ---\n"))
        for cell in notebook.cells:
            if cell.cell_type == "code" and cell.source.startswith("# Your turn"):
                cell.source = next(parts)
        assert next(parts, None) is None, "a solution without a cell"
    if check:
        notebook.cells.append(nbformat.v4.new_code_cell(check))
    where = {"metadata": {"path": str(folder)}}

    def once():
        fresh = copies.deepcopy(notebook)
        NotebookClient(fresh, timeout=600, resources=where, allow_errors=forgive).execute()
        return fresh

    return patient(once)


def copy(lab, tmp_path):
    """The folder of one lab, with its data, in a place that the test may change."""
    folder = tmp_path / lab
    shutil.copytree(str(LABS / lab), str(folder))
    fetch(lab, folder)
    return folder


def check_of(lab):
    """The facts that must hold after the last cell."""
    return (CHECKS / (lab + ".py")).read_text(encoding="utf-8")


def errors(cell):
    """The errors in the output of one cell."""
    return [out.ename for out in cell.get("outputs", []) if out.output_type == "error"]


@pytest.mark.parametrize("lab", PYTHON_LABS)
def test_falsify_nbk_001_each_notebook_runs_and_its_facts_hold(lab, tmp_path):
    """Each code cell runs. A cell raises if, and only if, the lesson says so with a tag."""
    folder = copy(lab, tmp_path)
    done = run(read(folder), folder, check_of(lab))
    for cell in done.cells:
        if cell.cell_type == "code" and cell.source.strip():
            assert cell.execution_count
            assert bool(errors(cell)) == (RAISES in cell.metadata.get("tags", [])), cell.source


@pytest.mark.parametrize("lab", SOLVED_LABS)
def test_falsify_nbk_002_the_exercise_has_a_solution(lab, tmp_path):
    """The self-check says Good for the solution, and it does not say Good for the starter."""
    folder = copy(lab, tmp_path)
    solution = (CHECKS / "solutions" / (lab + ".py")).read_text(encoding="utf-8")
    judged = []
    for answer in (None, solution):
        cells = run(read(folder), folder, solution=answer).cells
        last = [cell for cell in cells if cell.cell_type == "code" and cell.source.strip()][-1]
        judged.append("".join(out.get("text", "") for out in last.outputs))
    assert "Good" not in judged[0] and "Good" in judged[1], judged


@pytest.mark.parametrize("planted", ["1 / 0", "raw_data[0]['age_group'] = 'x'"])
def test_falsify_nbk_003_a_broken_notebook_is_refused(planted, tmp_path):
    """The run can fail: on a cell that raises, and on a cell that changes the result."""
    folder = copy("pipeline", tmp_path)
    notebook = read(folder)
    notebook.cells.append(nbformat.v4.new_code_cell(planted))
    with pytest.raises(CellExecutionError):
        run(notebook, folder, check_of("pipeline"))


def test_falsify_nbk_004_each_lab_is_tested_and_clean():
    """Each folder has a check, and no notebook ships with old output."""
    labs = {path.name for path in LABS.iterdir() if path.is_dir()}
    checked = {path.stem for path in CHECKS.glob("*.*") if path.suffix != ".json"}
    solved = {name.split("/")[0] for name in EXERCISES}
    assert labs == checked | solved | {"pyspark"}
    for path in LABS.glob("*/*.ipynb"):
        for cell in nbformat.read(str(path), as_version=4).cells:
            assert not cell.get("outputs") and not cell.get("execution_count"), path


@pytest.mark.parametrize("name", EXERCISES)
def test_falsify_nbk_005_each_exercise_can_be_solved(name, tmp_path):
    """The solution runs and passes the self-check. The starter passes no line of it."""
    lab, stem = name.split("/")
    folder = copy(lab, tmp_path)
    text = (CHECKS / "solutions" / (name + ".py")).read_text(encoding="utf-8")
    starter, solved = read(folder, stem + ".ipynb"), read(folder, stem + ".ipynb")
    for part in text.split("# cell ")[1:]:
        number, code = part.split("\n", 1)
        assert solved.cells[int(number)].cell_type == "code", number
        solved.cells[int(number)].source = code.strip()
    solved = run(solved, folder)
    left = [cell.source for cell in solved.cells if cell.cell_type == "code"]
    assert all(left), "a cell without a solution"
    if not left[-1].startswith("# Check your work"):
        return
    good = solved.cells[-1].outputs[0].text.splitlines()
    assert good and all(line.startswith("Good") for line in good), good
    bad = run(starter, folder, forgive=True).cells[-1].outputs[0].text.splitlines()
    assert len(bad) == len(good) and all(line.startswith("Not yet") for line in bad), bad


@pytest.mark.parametrize("code, tries", [(503, 3), (404, 1)])
def test_falsify_nbk_006_only_a_busy_server_is_asked_again(code, tries):
    """A 503 of the data server is no fault of a lab. A 404 is one, and it is red at once."""
    asked = []

    def action():
        asked.append(code)
        raise urllib.error.HTTPError("https://example.org", code, "planted", None, None)

    with pytest.raises(urllib.error.HTTPError):
        patient(action, waits=(0, 0))
    assert len(asked) == tries

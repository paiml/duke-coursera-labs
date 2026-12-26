"""Put one lab of one release into an open Jupyter lab, and run it there.

In a cell of the author's lab:

    !git clone -q --depth 1 -b v1.3.0 https://github.com/paiml/duke-coursera-labs /tmp/release
    !python /tmp/release/scripts/deploy_jupyter.py notebooks pipeline

The kinds are notebooks (a folder of this repository) and patches (repairs for a folder
that is in the lab already). Then press "Publish lab".
"""

import json
import os
import shutil
import subprocess
import sys

RELEASE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def tell(command, folder):
    """Run one command and return its exit code and its output."""
    done = subprocess.run(
        command, cwd=folder, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, check=False
    )
    return done.returncode, done.stdout.decode()


def restore(name, patch, folder):
    """Take the files that the patch changes from the commit that it is made for."""
    with open(os.path.join(RELEASE, "patches", "pins.txt"), encoding="utf-8") as pins:
        commit = dict((line.split()[0], line.split()[2]) for line in pins)[name]
    with open(patch, encoding="utf-8") as lines:
        files = [line[len("--- a/") :].strip() for line in lines if line.startswith("--- a/")]
    tell(["git", "fetch", "-q", "origin", commit], folder)
    tell(["git", "checkout", "-q", commit, "--"] + files, folder)


def place(kind, name, work):
    """Copy the files or repair the folder. Return the folder with the notebooks."""
    if kind == "patches":
        folder = os.path.join(work, name)
        patch = os.path.join(RELEASE, "patches", name + ".patch")
        if tell(["git", "apply", "--reverse", "--check", patch], folder)[0]:
            restore(name, patch, folder)
            code, output = tell(["git", "apply", patch], folder)
            if code:
                sys.exit("deploy: the patch does not fit\n" + output)
        return folder
    source = os.path.join(RELEASE, "notebooks", name)
    for file in sorted(os.listdir(source)):
        if file.endswith((".ipynb", ".csv")):
            shutil.copyfile(os.path.join(source, file), os.path.join(work, file))
    return work


def unplanned(notebook):
    """The cells that raise although the lesson does not plan it."""
    for number, cell in enumerate(notebook["cells"]):
        if "raises-exception" not in cell["metadata"].get("tags", []):
            for output in cell.get("outputs", []):
                if output["output_type"] == "error":
                    yield number, output["ename"]


def walk(folder):
    """Run a copy of each notebook with the packages of this lab, and report."""
    copy = os.path.join("/tmp", "walk-" + str(os.getpid()))
    shutil.copytree(folder, copy, ignore=shutil.ignore_patterns(".git", "venv"))
    for file in sorted(os.listdir(copy)):
        if file.endswith(".ipynb"):
            command = ["jupyter", "nbconvert", "--to", "notebook", "--inplace", "--execute"]
            code, output = tell(command + ["--allow-errors", file], copy)
            if code:
                print(file, "did not run", output[-400:])
                continue
            with open(os.path.join(copy, file), encoding="utf-8") as done:
                print(file, "unplanned errors:", list(unplanned(json.load(done))))
    shutil.rmtree(copy)


def main(arguments, work):
    """Deploy, write VERSION and walk."""
    if len(arguments) != 2 or arguments[0] not in ("notebooks", "patches"):
        sys.exit(__doc__)
    kind, name = arguments
    if name != os.path.basename(name) or name.startswith("."):
        sys.exit("deploy: this is not a lab")
    folder = place(kind, name, work)
    tag = tell(["git", "describe", "--tags", "--always"], RELEASE)[1].strip()
    with open(os.path.join(folder, "VERSION"), "w", encoding="utf-8") as version:
        version.write(tag + "\n")
    print("ok deploy", name, tag, flush=True)
    walk(folder)


if __name__ == "__main__":
    main(sys.argv[1:], os.path.join(os.path.expanduser("~"), "work"))

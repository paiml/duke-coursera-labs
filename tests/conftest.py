"""Each lab is a folder that runs on its own, so load its files by path."""

import importlib
import sys
from pathlib import Path

import pytest

LABS = Path(__file__).resolve().parent.parent / "labs"
SHARED_NAMES = (
    "app",
    "train",
    "csvcli",
    "validate",
    "register_model",
    "locustfile",
    "nlib",
    "elo",
    "debug",
)


@pytest.fixture(name="load")
def fixture_load(monkeypatch):
    """Return load(lab, module): import one file of one lab, and nothing else."""

    def forget():
        for name in list(sys.modules):
            if name.split(".")[0] in SHARED_NAMES:
                del sys.modules[name]

    def load(folder, module):
        forget()
        monkeypatch.syspath_prepend(str(LABS / folder))
        return importlib.import_module(module)

    yield load
    forget()

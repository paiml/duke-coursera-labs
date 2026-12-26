"""scripts/deploy.sh never leaves the project folder."""

import subprocess
from pathlib import Path

import pytest

SCRIPT = Path(__file__).resolve().parent.parent / "scripts" / "deploy.sh"


@pytest.mark.parametrize(
    "tag,lab", [("v1.0.0", "../x"), ("v1..0", "app"), ("v1", "/etc"), ("v1", "a b")]
)
def test_a_path_that_leaves_the_folder_is_refused(tmp_path, tag, lab):
    """The script stops before it downloads or moves anything."""
    command = ["sh", str(SCRIPT), tag, lab]
    result = subprocess.run(
        command, env={"HOME": str(tmp_path), "PATH": "/usr/bin:/bin"}, check=False
    )
    assert result.returncode == 2
    assert not list(tmp_path.iterdir())

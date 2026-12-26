"""The small command line labs: the phrase repeater and the program for the debugger."""

import runpy
import subprocess
import sys
from pathlib import Path

LABS = Path(__file__).resolve().parent.parent / "labs"


def phrase(*words):
    """Run phrase.sh."""
    command = ["bash", str(LABS / "phrase-repeater" / "phrase.sh"), *words]
    return subprocess.run(command, capture_output=True, text=True, check=False)


def test_falsify_cmd_001_an_option_after_reverse_still_counts():
    """The old script skipped the word after --reverse."""
    want = "olleh\nolleh\n"
    assert phrase("--reverse", "--count", "2", "--phrase", "hello").stdout == want
    assert phrase("--count", "2", "--phrase", "hello", "--reverse").stdout == want
    assert phrase("-c", "1", "-p", "two  spaces").stdout == "two  spaces\n"
    assert phrase().stdout == "hello world\n" * 5


def test_falsify_cmd_002_an_unknown_option_is_refused_by_name():
    """A typo must not look like success."""
    result = phrase("--cuont", "2")
    assert result.returncode == 2 and "--cuont" in result.stderr


def test_falsify_cmd_003_the_breakpoint_of_the_lab_text_stops_in_the_generator():
    """The text says: set a breakpoint on line 14, step, and print the variables."""
    steps = "b 14\nc\np sorted(attacks)\nn\np attack in attacks\nq\n"
    done = subprocess.run(
        [sys.executable, "-m", "pdb", "debug.py"],
        cwd=LABS / "debug-generators",
        input=steps,
        capture_output=True,
        text=True,
        check=False,
    )
    assert "lazy_return_random_attacks()" in done.stdout
    assert "['arm_triangle', 'kimura', 'knee_bar']" in done.stdout
    assert "True" in done.stdout


def test_the_program_prints_five_attacks(load, capsys):
    """Each attack comes with its part of the body."""
    program = load("debug-generators", "debug").__file__
    assert not capsys.readouterr().out
    runpy.run_path(program, run_name="__main__")
    lines = capsys.readouterr().out.splitlines()
    assert len(lines) == 5 and all(line.endswith("er_body") for line in lines)

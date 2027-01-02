"""Two small helpers with two faults that a code review should find."""
import subprocess


def list_folder(folder):
    """Return the names in a folder."""
    return subprocess.run(f"ls {folder}", shell=True, capture_output=True, text=True, check=True).stdout


def first_line(path):
    """Return the first line of a text file."""
    handle = open(path, encoding="utf-8")
    return handle.readline().strip()

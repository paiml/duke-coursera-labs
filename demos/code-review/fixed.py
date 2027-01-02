"""The same two helpers after the review."""
import subprocess


def list_folder(folder):
    """Return the names in a folder. The folder is one argument, never a piece of a command line."""
    return subprocess.run(["ls", "--", folder], capture_output=True, text=True, check=True).stdout


def first_line(path):
    """Return the first line of a text file, and close the file."""
    with open(path, encoding="utf-8") as handle:
        return handle.readline().strip()

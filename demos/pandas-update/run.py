"""Type steps.py into a Python console, one line at a time, and show what it answers."""
import code
import sys

console = code.InteractiveConsole()
with open("steps.py", encoding="utf-8") as steps:
    for line in steps.read().splitlines():
        print(">>>", line, flush=True)
        console.push(line)
        sys.stderr.flush()

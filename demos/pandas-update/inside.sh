#!/bin/sh
# Runs in the container: pinned pandas, then the lines of the lesson.
set -eu
pip install -q --disable-pip-version-check --root-user-action=ignore pandas==3.1.2
python -c 'import pandas; print("pandas", pandas.__version__)'
# pandas also warns about the chained write near the end; the warning is left out here
python -W "ignore::Warning" run.py 2>&1

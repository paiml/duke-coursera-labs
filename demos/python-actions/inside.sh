#!/bin/sh
# Runs in the container: the two steps of the workflow.
set -eu
export PIP_DISABLE_PIP_VERSION_CHECK=1 PIP_ROOT_USER_ACTION=ignore PIP_QUIET=1
python -m pip install -e . pytest==9.2.0 >&2
python -c 'import sys; print("Python", "%d.%d" % sys.version_info[:2])'
python -m pytest -q -p no:cacheprovider

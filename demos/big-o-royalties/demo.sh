#!/bin/sh
# The command that the film of this lesson shows. Plain Python, no packages.
set -eu
cd "$(dirname "$0")" || exit 1
printf '$ python3 royalties.py\n'
python3 royalties.py

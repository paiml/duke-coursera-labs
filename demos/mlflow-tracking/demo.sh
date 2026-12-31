#!/bin/sh
# The two commands that the film of this lesson shows. The runs go to a local database file, not to a server.
set -eu
cd "$(dirname "$0")" || exit 1
python3 -m venv .venv
.venv/bin/pip install -q mlflow-skinny==3.18.2 scikit-learn==1.7.2 pandas==2.3.3 sqlalchemy==2.0.45 alembic==1.17.2 >&2
export MLFLOW_DISABLE_AGENT_HINT=1 MLFLOW_DISABLE_TELEMETRY=true
for script in track.py autolog.py; do
  printf '$ python %s\n' "${script}"
  .venv/bin/python "${script}" 2>/dev/null
done

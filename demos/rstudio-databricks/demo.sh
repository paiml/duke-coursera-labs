#!/bin/sh
# What the film of this lesson shows: the SQL that dplyr code turns into. R runs in a pinned container;
# the image installs packages from its own dated snapshot, so the versions stay the same.
set -eu
here="$(cd "$(dirname "$0")" && pwd)"
printf '$ Rscript trips_sql.R\n'
docker run --rm --network host -v "${here}:/demo:ro" -w /demo rocker/r-ver:4.5.2 sh -c '
  install2.r --error dplyr dbplyr sparklyr pysparklyr >&2
  Rscript trips_sql.R
  Rscript -e "invisible(parse(\"connect.R\"))"
'

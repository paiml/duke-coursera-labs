#!/bin/sh
# Run the Julia, R and Spark notebooks: all code cells in order, then the facts in checks/.
# Use: sh scripts/kernels.sh
set -eu

JULIA='julia:1.10-bookworm@sha256:09ead8723baf4b04cc15ca2af5bfd7410a0f8959e1cb5ad728c093def6962d08'
R='r-base:4.4.2@sha256:fe9b29520eeb5292d814b0958783c0ddfcdab37402967a3e67307604354f98d7'
SPARK='apache/spark:3.5.3-python3@sha256:d0f5d63bfbbffdbec08debb4911554ba671a2fa7398374db8db314d80328f576'

cells() {
  jq -r -f scripts/code-cells.jq "notebooks/$1"/*.ipynb
}

in_box() {
  image="$1"
  shift
  docker run --rm --interactive --memory 4g "${image}" "$@"
}

{
  echo 'import Pkg; Pkg.add("DataFrames"; io = devnull)'
  # The learner types the code of the instruction cell into the empty cell.
  cells hello-julia
  jq -r -f scripts/first-cell.jq notebooks/hello-julia/hello-julia.ipynb | sed -n '/^```julia/,/^```$/p' | sed '/^```/d'
  cat checks/hello-julia.jl
  # A new module is a new kernel.
  echo 'module Elo'
  cells julia-elo
  cat checks/julia-elo.jl
  echo 'end'
} | in_box "${JULIA}" julia -

{
  cells r-elo
  cat checks/r-elo.R
} | in_box "${R}" Rscript -

docker run --rm --memory 4g --volume "${PWD}:/src:ro" --workdir /tmp "${SPARK}" \
  /opt/spark/bin/spark-submit --conf spark.ui.enabled=false /src/checks/pyspark/run.py /src/notebooks/pyspark

echo 'ok kernels: five notebooks'

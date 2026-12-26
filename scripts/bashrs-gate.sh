#!/bin/sh
# Lint one shell script or Dockerfile with bashrs. An error or a warning stops the gate.
set -eu

FILE="${1:?file}"
OUT="$(bashrs lint "${FILE}" 2>&1)" || true

case "${OUT}" in
  *"[error]"* | *"[warning]"*)
    printf '%s\n' "${OUT}"
    exit 1
    ;;
  *"No issues found"* | *"0 warning(s)"*)
    echo "ok bashrs ${FILE}"
    ;;
  *)
    printf '%s\n' "${OUT}"
    echo "bashrs gave no verdict for ${FILE}" >&2
    exit 1
    ;;
esac

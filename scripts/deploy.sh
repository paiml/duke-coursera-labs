#!/bin/sh
# Put one lab of one release into the open Coursera lab. Run it in the author's lab
# terminal, then press "Publish lab".
# Use: curl -fsSL https://raw.githubusercontent.com/paiml/duke-coursera-labs/v1.1.0/scripts/deploy.sh | sh -s v1.1.0 flask-change-microservice
# A third word names the kind of lab:
#   labs       a folder in ~/project (this is the default)
#   lessons    the same, for the Python courses
#   notebooks  the files go into ~/work, where Jupyter opens them
#   patches    repair ~/work/NAME in Jupyter. In VS Code, ~/NAME is part of the lab image,
#              so the script repairs a copy of it in ~/project
set -eu

TAG="${1:?tag}"
LAB="${2:?lab}"
KIND="${3:-labs}"

OUTSIDE='[^a-z0-9.-]'
UP='[.][.]'

# Only letters, digits, dots and dashes, and never two dots. So the paths below stay inside.
if printf '%s' "${TAG}${LAB}" | grep -q -e "${OUTSIDE}" -e "${UP}"; then
  echo 'deploy: this is not a tag and a lab' >&2
  exit 2
fi
case "${KIND}" in
  labs | lessons) PLACE="${HOME:?}/project" ;;
  patches)
    PLACE="${HOME:?}/project"
    if [ -d "${HOME:?}/work/${LAB}" ]; then
      PLACE="${HOME:?}/work"
    fi
    ;;
  notebooks) PLACE="${HOME:?}/work" ;;
  *)
    echo 'deploy: this is not a kind of lab' >&2
    exit 2
    ;;
esac

WORK="$(mktemp -d)" # bashrs disable-line=REL002
curl -fsSL "https://codeload.github.com/paiml/duke-coursera-labs/tar.gz/refs/tags/${TAG}" -o "${WORK}/release.tgz"
mkdir -p "${WORK}/new" "${WORK}/before"
tar -xzf "${WORK}/release.tgz" -C "${WORK}/new" --strip-components 1 # bashrs disable-line=SEC010,SEC014
cd "${PLACE}" || exit 1

if [ "${KIND}" = notebooks ]; then
  test -f "${WORK}/new/notebooks/${LAB}/example.toml"
  for file in "${WORK}/new/notebooks/${LAB}"/*.ipynb "${WORK}/new/notebooks/${LAB}"/*.csv; do
    test -f "${file}" || continue
    name="${file##*/}"
    if [ -e "./${name}" ]; then
      cp "./${name}" "${WORK}/before/${name}" # bashrs disable-line=SEC010,SEC014
    fi
    cp "${file}" "./${name}" # bashrs disable-line=SEC010,SEC014
    cmp "${file}" "./${name}"
  done
  printf '%s\n' "${TAG}" >./VERSION
else
  if [ -e "./${LAB}" ]; then
    mv "./${LAB}" "${WORK}/before/" # bashrs disable-line=SEC010,SEC014
  fi
  if [ "${KIND}" = patches ]; then
    SOURCE="${HOME:?}/${LAB}"
    if [ -d "${WORK}/before/${LAB}" ]; then
      SOURCE="${WORK}/before/${LAB}"
    fi
    cp -R "${SOURCE}" "./${LAB}" # bashrs disable-line=SEC010,SEC014
    patch -d "./${LAB}" -p1 <"${WORK}/new/patches/${LAB}.patch"
  else
    test -f "${WORK}/new/${KIND}/${LAB}/example.toml"
    cp -R "${WORK}/new/${KIND}/${LAB}" "./${LAB}" # bashrs disable-line=SEC010,SEC014
    diff -r "${WORK}/new/${KIND}/${LAB}" "./${LAB}"
  fi
  printf '%s\n' "${TAG}" >"./${LAB}/VERSION"
fi
echo "ok deploy ${LAB} ${TAG}. The old files are in ${WORK}/before until this lab session ends."

#!/bin/sh
# Put one lab of one release into the open VS Code lab of Coursera. Run it in the author's lab
# terminal, then press "Publish lab".
# Use: curl -fsSL https://raw.githubusercontent.com/paiml/duke-coursera-labs/v1.3.0/scripts/deploy.sh | sh -s v1.3.0 flask-change-microservice
# A third word names the kind of lab:
#   labs       a folder in ~/project (this is the default)
#   lessons    the same, for the Python courses
#   patches    ~/NAME is part of the lab image, so repair a copy of it in ~/project
# For Jupyter labs see deploy_jupyter.py.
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
  labs | lessons | patches) ;;
  *)
    echo 'deploy: this is not a kind of lab' >&2
    exit 2
    ;;
esac

WORK="$(mktemp -d)" # bashrs disable-line=REL002
curl -fsSL "https://codeload.github.com/paiml/duke-coursera-labs/tar.gz/refs/tags/${TAG}" -o "${WORK}/release.tgz"
mkdir -p "${WORK}/new" "${WORK}/before"
tar -xzf "${WORK}/release.tgz" -C "${WORK}/new" --strip-components 1 # bashrs disable-line=SEC010,SEC014
cd "${HOME:?}/project" || exit 1

if [ -e "./${LAB}" ]; then
  mv "./${LAB}" "${WORK}/before/" # bashrs disable-line=SEC010,SEC014
fi
if [ "${KIND}" = patches ]; then
  cp -R "${HOME:?}/${LAB}" "./${LAB}" # bashrs disable-line=SEC010,SEC014
  # The image can hold an older commit, so go to the commit that the patch is made for.
  LINE="^${LAB} "
  PIN="$(grep -e "${LINE}" "${WORK}/new/patches/pins.txt" | cut -d ' ' -f 3)"
  git -C "./${LAB}" fetch -q origin "${PIN}"
  git -C "./${LAB}" reset -q --hard "${PIN}"
  git -C "./${LAB}" apply "${WORK}/new/patches/${LAB}.patch"
else
  test -f "${WORK}/new/${KIND}/${LAB}/example.toml"
  cp -R "${WORK}/new/${KIND}/${LAB}" "./${LAB}" # bashrs disable-line=SEC010,SEC014
  diff -r "${WORK}/new/${KIND}/${LAB}" "./${LAB}"
fi
printf '%s\n' "${TAG}" >"./${LAB}/VERSION"
echo "ok deploy ${LAB} ${TAG}. The old files are in ${WORK}/before until this lab session ends."

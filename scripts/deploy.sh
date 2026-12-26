#!/bin/sh
# Put one lab of one release into the open Coursera lab. Run it in the author's lab
# terminal, then press "Publish lab".
# Use: curl -fsSL https://raw.githubusercontent.com/paiml/duke-coursera-labs/v1.0.0/scripts/deploy.sh | sh -s v1.0.0 flask-change-microservice
set -eu

TAG="${1:?tag}"
LAB="${2:?lab}"

OUTSIDE='[^a-z0-9.-]'
UP='[.][.]'

# Only letters, digits, dots and dashes, and never two dots. So the paths below stay inside.
if printf '%s' "${TAG}${LAB}" | grep -q -e "${OUTSIDE}" -e "${UP}"; then
  echo 'deploy: this is not a tag and a lab' >&2
  exit 2
fi

WORK="$(mktemp -d)" # bashrs disable-line=REL002
curl -fsSL "https://codeload.github.com/paiml/duke-coursera-labs/tar.gz/refs/tags/${TAG}" -o "${WORK}/release.tgz"
mkdir -p "${WORK}/new"
tar -xzf "${WORK}/release.tgz" -C "${WORK}/new" --strip-components 1 # bashrs disable-line=SEC010,SEC014
test -f "${WORK}/new/labs/${LAB}/example.toml"

cd "${HOME:?}/project" || exit 1
if [ -e "./${LAB}" ]; then
  mv "./${LAB}" "${WORK}/before" # bashrs disable-line=SEC010,SEC014
fi
cp -R "${WORK}/new/labs/${LAB}" "./${LAB}" # bashrs disable-line=SEC010,SEC014
diff -r "${WORK}/new/labs/${LAB}" "./${LAB}"
printf '%s\n' "${TAG}" >"./${LAB}/VERSION"
echo "ok deploy ${LAB} ${TAG}. The old files are in ${WORK}/before until this lab session ends."

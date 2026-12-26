#!/bin/sh
# Put one lab of one release into the open Coursera lab. Run it in the author's lab
# terminal, then press "Publish lab".
# Use: curl -fsSL https://raw.githubusercontent.com/paiml/duke-coursera-labs/v1.0.0/scripts/deploy.sh | sh -s v1.0.0 flask-change-microservice
set -eu

TAG="${1:?tag}"
LAB="${2:?lab}"
PROJECT="${HOME:?}/project"

case "${TAG}${LAB}" in
  *[!a-z0-9.-]* | *..*)
    echo 'deploy: a tag and a lab have only letters, digits, dots and dashes' >&2
    exit 2
    ;;
  *) ;;
esac

WORK="$(mktemp -d)"
curl -fsSL "https://codeload.github.com/paiml/duke-coursera-labs/tar.gz/refs/tags/${TAG}" | tar -xz -C "${WORK}" --strip-components 1
test -f "${WORK}/labs/${LAB}/example.toml"

if [ -e "${PROJECT}/${LAB}" ]; then
  mv "${PROJECT}/${LAB}" "${WORK}/before"
fi
cp -R "${WORK}/labs/${LAB}" "${PROJECT}/${LAB}"
printf '%s\n' "${TAG}" >"${PROJECT}/${LAB}/VERSION"
diff -r -x VERSION "${WORK}/labs/${LAB}" "${PROJECT}/${LAB}"
echo "ok deploy ${LAB} ${TAG}, the old files are in ${WORK}/before"

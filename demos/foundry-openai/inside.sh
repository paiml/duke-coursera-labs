#!/bin/bash
# Inside the container: check the template, then see what the code sends.
set -euo pipefail
cd /work || exit 1
pip install -q --no-cache-dir --root-user-action=ignore --disable-pip-version-check openai==3.76.1
arch="$(uname -m)"
case "${arch}" in
  x86_64|amd64)
    bicep_asset="bicep-linux-x64"
    bicep_sha256="34ed5bae619f0f3ed2a131ea8b297a4a7236ca848ff31118a36732b52885a01f"
    ;;
  aarch64|arm64)
    bicep_asset="bicep-linux-arm64"
    bicep_sha256="d14c0eca310fba0e57215b8b36c00f8e7bdd08cff82ed7ab30a749effc971f7d"
    ;;
  *)
    printf 'unsupported architecture: %s\n' "${arch}" >&2
    exit 1
    ;;
esac
curl -sSfL -o /usr/local/bin/bicep \
  "https://github.com/Azure/bicep/releases/download/v0.50.24/${bicep_asset}"
printf '%s  /usr/local/bin/bicep\n' "${bicep_sha256}" | sha256sum -c --quiet -
chmod +x /usr/local/bin/bicep
export DOTNET_SYSTEM_GLOBALIZATION_INVARIANT=1

# run SHOWN COMMAND... : the line a learner types and its output; fail on non-zero exit
run() {
  printf '$ %s\n' "$1"
  shift
  "$@" 2>&1
  printf '\n'
}
build() { bicep build main.bicep --stdout | python resources.py; }
misspelled() {
  sed 's/    capacity: 10/    capcity: 10/' main.bicep >broken.bicep
  bicep build broken.bicep --stdout 2>&1 >/dev/null | grep -oE 'Warning BCP[0-9]+: .*' | sed 's/ \[https.*//'
}

run 'bicep --version' bicep --version
run 'bicep build main.bicep --stdout | python resources.py' build
run 'bicep build broken.bicep   # capacity spelled capcity' misspelled
run 'python try.py' python try.py

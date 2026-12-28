#!/bin/bash
# Inside the container: check the template, then see what the code sends.
set -eu
cd /work || exit 1
pip install -q --no-cache-dir --root-user-action=ignore --disable-pip-version-check openai==3.76.1
curl -sSfL -o /usr/local/bin/bicep \
  https://github.com/Azure/bicep/releases/download/v0.50.24/bicep-linux-x64
chmod +x /usr/local/bin/bicep
export DOTNET_SYSTEM_GLOBALIZATION_INVARIANT=1

# run SHOWN COMMAND... : the line a learner types, what it prints, and a failure
run() {
  printf '$ %s\n' "$1"
  shift
  status=0
  "$@" 2>&1 || status=$?
  case "${status}" in
    0) ;;
    *) printf '[exit %s]\n' "${status}" ;;
  esac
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

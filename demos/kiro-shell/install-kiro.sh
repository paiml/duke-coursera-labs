#!/bin/sh
# Install one fixed Kiro CLI release into ~/bin, checked against its published sha256.
set -eu
version=3.14.0
file=kirocli-x86_64-linux.zip
url="https://prod.download.cli.kiro.dev/stable/${version}/${file}"

mkdir -p "${HOME}/bin" "${HOME}/downloads"
cp tools.sha256 "${HOME}/downloads/"
cd "${HOME}/downloads" || exit 1
curl -sSfLO "${url}"
sha256sum -c tools.sha256
unzip -o -q -j "${file}" kirocli/bin/kiro-cli -d "${HOME}/bin"

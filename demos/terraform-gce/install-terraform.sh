#!/bin/sh
# Install one fixed Terraform release into ~/bin, checked against its published sha256.
# Cloud Shell keeps the home folder, so it stays installed there.
set -eu
version=1.17.3
file="terraform_${version}_linux_amd64.zip"
url="https://releases.hashicorp.com/terraform/${version}/${file}"

mkdir -p "${HOME}/bin" "${HOME}/downloads"
cp tools.sha256 "${HOME}/downloads/"
cd "${HOME}/downloads" || exit 1
curl -sSfLO "${url}"
sha256sum -c tools.sha256
unzip -o -q "${file}" terraform -d "${HOME}/bin"

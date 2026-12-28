#!/bin/sh
# Install one fixed Hugo release into ~/bin, checked against its published sha256.
# A learner runs this in a codespace; the publishing workflow runs the same file.
set -eu
version=0.172.4
file="hugo_${version}_linux-amd64.tar.gz"
url="https://github.com/gohugoio/hugo/releases/download/v${version}/${file}"

mkdir -p "${HOME}/bin" "${HOME}/downloads"
cp tools.sha256 "${HOME}/downloads/"
cd "${HOME}/downloads" || exit 1
curl -sSfLO "${url}"
sha256sum -c tools.sha256
tar -xzf "${file}" hugo
mv hugo "${HOME}/bin/hugo"

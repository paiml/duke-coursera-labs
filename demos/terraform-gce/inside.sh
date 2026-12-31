#!/bin/sh
# Inside the container: the lesson's commands, each with what it prints.
set -eu
files="$(cd "$(dirname "$0")" && pwd)"
export HOME=/home/vscode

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
add_to_path() { export PATH="${HOME}/bin:${PATH}"; }
# A plan of something new asks Google nothing. It is run here with a made-up token and no way
# out to the network, which proves it; in Cloud Shell the learner is already signed in.
plan() {
  GOOGLE_OAUTH_ACCESS_TOKEN=not-a-token HTTPS_PROXY=http://127.0.0.1:9 \
    terraform plan -no-color -var project=my-project-id
}
plan_short() { plan | grep -E 'will be created|machine_type|image |zone |^Plan'; }

mkdir -p "${HOME}/terraform-vm"
cd "${HOME}/terraform-vm" || exit 1
cp "${files}/install-terraform.sh" "${files}/tools.sha256" "${files}/instance.tf" .

run 'sh install-terraform.sh' sh install-terraform.sh
run 'export PATH="$HOME/bin:$PATH"' add_to_path
run 'terraform version' terraform version
run 'cat instance.tf' cat instance.tf
run 'terraform init' terraform init -no-color
run 'terraform fmt -check' terraform fmt -check
run 'terraform validate' terraform validate -no-color
run 'terraform plan -var project=my-project-id | grep -E "will be created|machine_type|image |zone |^Plan"' plan_short

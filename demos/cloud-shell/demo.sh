#!/bin/sh
# The commands that the film of this lesson shows in a cloud shell: clone a project, write a small script, run it.
# In the film the script is typed in the editor of the shell; here it is copied from this folder.
set -eu
cd "$(dirname "$0")" || exit 1
here="${PWD}"

show() {
  printf '$ %s\n' "$*"
  "$@" 2>&1
}

show git clone https://github.com/paiml/duke-coursera-labs.git
show cd duke-coursera-labs/labs/regex-search || exit 1
cp "${here}/count.sh" count.sh
show cat count.sh
show bash count.sh
show bash count.sh sea

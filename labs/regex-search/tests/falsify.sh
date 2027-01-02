#!/usr/bin/env bash
# A test that cannot fail proves nothing. Each line of FAULTS is a test and a fault for it, planted in a
# copy of this folder. The test must be green before the fault and red after it. A test without a line stops the run.
set -euo pipefail
cd "$(dirname "$0")/.." || exit 1

FAULTS='novel one-word-more
lab_commands other-option
page changed-command
page command-without-the-novel
page block-of-another-kind
page block-with-tildes
page block-in-a-quote
page tildes-in-a-block
page block-of-html
page block-in-a-list
page command-of-the-readme
page old-address
numbers words
numbers words-of-other-versions
numbers chapters
numbers one-number-more
numbers one-small-number-more
numbers wrong-year
steps wrong-exit-code
steps wrong-answer
top_words capitals
top_words leading-quote
top_words trailing-quote
top_words empty-line
top_words typographic-apostrophe
top_words_usage exit-code
executable no-x
private mail-address
private home-folder
private token
private token-in-a-script
private token-of-npm
private token-of-an-unknown-kind
private access-key
private private-key'

work="$(mktemp -d)"
trap 'rm -rf "${work:?}"' EXIT

# In place without sed -i, which is not the same on Linux and macOS.
edit() {
  local file="$1" before after
  before="$(cksum <"${file}")"
  after="$(sed "$2" "${file}")" || return 1
  printf '%s\n' "${after}" >"${file}"
  if [ "$(cksum <"${file}")" = "${before}" ]; then
    echo "the fault for ${file} changed nothing" >&2
    return 1
  fi
}

# The private data below is made up, and written in two parts, so that the test can read this file too.
plant() {
  local some=0123456789ABCDEFabcd
  case "$1" in
    one-word-more) printf 'sun\n' >>mobydick.txt ;;
    other-option) edit steps.toml 's/grep -o -i -w sun/grep -o -w sun/' ;;
    changed-command) edit exercises.md 's/^wc -w mobydick.txt$/wc -m mobydick.txt/' ;;
    command-without-the-novel) edit exercises.md 's/^wc -l mobydick.txt$/&\nls -l/' ;;
    block-of-another-kind) printf '\n\140\140\140sh\ngrep -c whale mobydick.txt\n\140\140\140\n' >>exercises.md ;;
    block-with-tildes) printf '\n~~~\ngrep -c whale mobydick.txt\n~~~\n' >>exercises.md ;;
    block-in-a-quote) printf '\n>     grep -c whale mobydick.txt\n' >>exercises.md ;;
    tildes-in-a-block) edit exercises.md 's/^wc -l mobydick.txt$/&\n~~~\nls -l\n~~~/' ;;
    block-of-html) printf '\n<pre>\ngrep -c whale mobydick.txt\n</pre>\n' >>exercises.md ;;
    block-in-a-list) printf '\n-     grep -c whale mobydick.txt\n' >>exercises.md ;;
    command-of-the-readme) edit example.toml 's/^run = "grep -o -i -w sun/run = "grep -o -w sun/' ;;
    old-address) edit exercises.md 's,^git clone .*,git clone https://github.com/someone/regex-search,' ;;
    words) edit exercises.md 's/212785/200000/' ;;
    words-of-other-versions) edit exercises.md 's/212784/212783/' ;;
    chapters) edit exercises.md 's/135 chapters/90 chapters/' ;;
    one-number-more) printf '\nThe word sun occurs 120 times.\n' >>exercises.md ;;
    one-small-number-more) printf '\nThe word sun occurs 99 times.\n' >>exercises.md ;;
    wrong-year) edit exercises.md 's/(1851)/(1899)/' ;;
    wrong-exit-code) edit steps.toml 's/^exit = 1$/exit = 0/' ;;
    wrong-answer) edit commands.out 's/^102$/103/' ;;
    capitals) edit solution/top-words.sh "s/| tr 'A-Z' 'a-z'/| cat/" ;;
    leading-quote) edit solution/top-words.sh "s/-e \"s.^'\*..\" //" ;;
    trailing-quote) edit solution/top-words.sh "s/-e \"s.'\*.\$..\" //" ;;
    empty-line) edit solution/top-words.sh "s, -e '/^\$/d',," ;;
    typographic-apostrophe) edit solution/top-words.sh 's,^sed .* "${file}",cat "${file}",' ;;
    exit-code) edit solution/top-words.sh 's/^  exit 2$/  exit 0/' ;;
    no-x) chmod a-x solution/top-words.sh ;;
    mail-address) printf 'Questions: learner%s\n' '@example.com' >>exercises.md ;;
    home-folder) printf 'Look in /home%s\n' '/learner/project' >>exercises.md ;;
    token) printf 'ghp%s\n' "_${some}" >>exercises.md ;;
    token-in-a-script) printf '# ghp%s\n' "_${some}" >>tests/falsify.sh ;;
    token-of-npm) printf '# npm%s\n' "_${some}" >>solution/top-words.sh ;;
    token-of-an-unknown-kind) printf '# %s\n' "${some}${some}" >>solution/top-words.sh ;;
    access-key) printf 'AKIA%s\n' "${some:0:16}" >>exercises.md ;;
    private-key) printf '%s\n' "-----BEGIN RSA"" PRIVATE KEY-----" >>exercises.md ;;
    *) echo "no fault has the name $1" >&2; return 1 ;;
  esac
}

falsify() {
  local name="$1" fault="$2" copy="${work}/$1-$2" output code=0
  mkdir -p "${copy}"
  tar -cf - --exclude=.git . | tar -xf - -C "${copy}"
  cd "${copy}" || return 1
  if ! ./tests/run.sh "${name}" >/dev/null; then
    echo "${name} is red before the fault" >&2
    return 1
  fi
  plant "${fault}" || return 1
  output="$(./tests/run.sh "${name}" 2>&1)" || code="$?"
  if [ "${code}" -ne 1 ] || [ "${output%%$'\n'*}" != "FAIL ${name}" ]; then
    echo "${name} did not see its fault ${fault} (exit code ${code})" >&2
    printf '%s\n' "${output}" >&2
    return 1
  fi
  echo "red as it should be: ${name}, ${fault}"
}

root="${PWD}"
./tests/run.sh --list >"${work}/names"
while IFS= read -r name; do
  if ! grep -q "^${name} " <<<"${FAULTS}"; then
    echo "no fault is written for the test ${name}" >&2
    exit 1
  fi
done <"${work}/names"
while read -r name fault; do
  cd "${root}" || exit 1
  falsify "${name}" "${fault}" </dev/null || exit 1
done <<<"${FAULTS}"

#!/usr/bin/env bash
# The tests of this lab. Usage: run.sh [TEST ...], without a name all of them.
# run.sh --list prints the names.
set -euo pipefail
cd "$(dirname "$0")/.." || exit 1

ALL="novel lab_commands page numbers steps top_words top_words_usage executable private"
TEXT_SHA256=1aa4a7a941ca2222f0a0f2f821400c2a1446ff261405b7d7defd8abcd8415f09

equal() {
  if [ "$2" != "$3" ]; then
    printf '  %s: expected [%s], got [%s]\n' "$1" "$2" "$3"
    return 1
  fi
}

# The novel is byte for byte the one that the answers belong to.
test_novel() {
  local sum
  sum="$(sha256sum mobydick.txt)" || return 1
  equal "sha256 of mobydick.txt" "${TEXT_SHA256}" "${sum%% *}"
}

# Each command of the lab page is a step, in the same order.
test_lab_commands() {
  local steps
  steps="$(sed -n "s/^type = '''\(.*\)'''\$/\1/p" steps.toml | grep -F -x -f tests/lab-commands.txt)" || return 1
  equal "lab commands in steps.toml" "$(cat tests/lab-commands.txt)" "${steps}"
}

# The code blocks of exercises.md hold the two lines that fetch the lab and then each step, character
# for character, and nothing else. Every kind of block counts: any language, ``` or ~~~, indented too.
test_page() {
  local steps blocks
  steps="$(sed -n "s/^type = '''\(.*\)'''\$/\1/p" steps.toml)"
  blocks="$(awk '/^[ \t>]*(```|~~~)/ { inside = !inside; next } (inside || /^(    |\t)/) && NF' exercises.md)" || return 1
  equal "code blocks of exercises.md" "$(cat tests/fetch-commands.txt)"$'\n'"${steps}" "${blocks}"
}

# says TEXT: exercises.md holds this text. A line break counts as a space.
says() {
  if [[ "${page}" != *"$1"* ]]; then
    printf '  exercises.md does not say: %s\n' "$1"
    return 1
  fi
}

# The numbers in the sentences are counted again here, and no other number of three digits or more is there.
test_numbers() {
  local page words plain lines chapters known rest
  page="$(tr '\n' ' ' <exercises.md)"
  words="$(LC_ALL=C.UTF-8 wc -w <mobydick.txt)" || return 1
  plain="$(LC_ALL=C wc -w <mobydick.txt)" || return 1
  lines="$(grep -c -E '^CHAPTER [0-9]+\.' mobydick.txt)" || return 1
  chapters="$(grep -o -E '^CHAPTER [0-9]+\.' mobydick.txt | sort -u | wc -l)" || return 1
  says "The second answer is ${words}. It is ${plain} in a terminal" || return 1
  says "the novel has ${chapters} chapters; why is the answer twice that?" || return 1
  equal "lines that start with a chapter number" "$((chapters * 2))" "${lines}" || return 1
  known="$(printf '%s\n' "${words}" "${plain}" "${chapters}" 1800 1851 1899)"
  rest="$(awk '/^```/ { inside = !inside; next } !inside' exercises.md | grep -o -E '[0-9]{3,}' | grep -v -x -F "${known}")" || true
  equal "numbers that no test knows" "" "${rest}"
}

test_steps() {
  ./tests/steps.sh
}

# tests/small-text.txt is our own: capitals, punctuation, both apostrophes, quotes, empty lines, a tie.
# It starts with a sign that is no letter, and one apostrophe stands alone: both would count as a word.
test_top_words() {
  local out
  out="$(./solution/top-words.sh tests/small-text.txt | sed 's/^ *//')" || return 1
  equal "words" "$(printf '5 the\n3 sea\n2 whale'"'"'s\n1 sun')" "${out}" || return 1
  out="$(printf 'b a a\n' | ./solution/top-words.sh /dev/stdin 1 | sed 's/^ *//')" || return 1
  equal "only one word" "2 a" "${out}"
}

test_top_words_usage() {
  local code
  code=0; ./solution/top-words.sh 2>/dev/null || code="$?"
  equal "exit code without a file" 2 "${code}" || return 1
  code=0; ./solution/top-words.sh mobydick.txt ten 2>/dev/null || code="$?"
  equal "exit code for a count that is no number" 2 "${code}" || return 1
  code=0; ./solution/top-words.sh no-such-file.txt 2>/dev/null || code="$?"
  equal "exit code for a file that is not there" 1 "${code}"
}

test_executable() {
  local file
  for file in tests/*.sh solution/*.sh; do
    [ -x "${file}" ] || { echo "  not executable: ${file}"; return 1; }
  done
}

# No mail address, no home folder of a person and no key or token in any file, this one too.
test_private() {
  local hits
  hits="$(grep -r -n -I -E --exclude-dir=.git -f tests/private-patterns.txt .)" || true
  equal "private data" "" "${hits}"
}

if [ "${1:-}" = '--list' ]; then
  tr ' ' '\n' <<<"${ALL}"
  exit 0
fi

call() {
  "test_${1}"
}

run_test() {
  local output
  if [[ " ${ALL} " != *" ${1} "* ]]; then
    echo "no test has the name $1" >&2
    exit 2
  fi
  if output="$(call "$1" 2>&1)"; then
    echo "ok   $1"
  else
    echo "FAIL $1"
    printf '%s\n' "${output}"
    return 1
  fi
}

if [ "$#" -eq 0 ]; then
  read -r -a names <<<"${ALL}"
else
  names=("$@")
fi
failed=0
for name in "${names[@]}"; do
  run_test "${name}" || failed=1
done
exit "${failed}"

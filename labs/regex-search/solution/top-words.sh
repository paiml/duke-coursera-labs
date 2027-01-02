#!/usr/bin/env bash
# Print the most common words of a text, one possible answer to "How could you improve it?".
# Usage: top-words.sh FILE [COUNT]
# "The", "the" and "the," are one word here, and an empty line is no word.
# A word is made of the letters a to z and may hold an apostrophe: a letter with an accent ends it.
set -euo pipefail
export LC_ALL=C

usage() {
  echo "usage: top-words.sh FILE [COUNT]" >&2
  exit 2
}

if [ "$#" -lt 1 ] || [ "$#" -gt 2 ]; then
  usage
fi
file="$1"
count="${2:-10}"
case "${count}" in
  '' | 0* | *[!0-9]*) usage ;;
esac
if [ -d "${file}" ] || ! test -r "${file}"; then
  echo "top-words.sh: cannot open ${file}" >&2
  exit 1
fi

# sed: a typographic apostrophe becomes a plain one.
# tr: small letters only, then a new line for everything that is not part of a word.
# sed: no quote at the edge of a word, no empty line.
# sed at the end: unlike head, it reads to the end, so that sort never writes to a closed pipe.
sed "s/’/'/g" "${file}" \
  | tr 'A-Z' 'a-z' \
  | tr -cs "a-z'" '\n' \
  | sed -e "s/^'*//" -e "s/'*\$//" -e '/^$/d' \
  | sort | uniq -c | sort -k1,1nr -k2,2 \
  | sed -n "1,${count}p"

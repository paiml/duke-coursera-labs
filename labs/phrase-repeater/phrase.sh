#!/usr/bin/env bash
# Repeat a phrase: ./phrase.sh --count 3 --phrase "hello world" --reverse

count=5              # how often to print the phrase
phrase='hello world' # the message
reverse=0            # 1 prints the phrase backwards

while [ "$#" -gt 0 ]; do
  case "$1" in
    -c | --count)
      count="$2"
      shift
      ;;
    -p | --phrase)
      phrase="$2"
      shift
      ;;
    -r | --reverse)
      reverse=1
      ;;
    *)
      echo "phrase.sh: unknown option: $1" >&2
      exit 2
      ;;
  esac
  shift
done

if [ "${reverse}" -eq 1 ]; then
  phrase="$(printf '%s\n' "${phrase}" | rev)"
fi

for ((i = 0; i < count; i++)); do
  printf '%s\n' "${phrase}"
done

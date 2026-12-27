#!/bin/sh
# How sure the model is of each answer that demo.sh prints. For every token of an answer: the probability of the chosen
# token less that of the next one; the smallest of these is the distance of the question. Under the smallest allowed
# distance the processor of a machine can turn the words round, so the check is red. margins.tsv holds what was measured
# when the questions were chosen. planted.json is a question that was too close: every run must find it so.
# Run in a copy of this folder where demo.sh has run, as ../check.sh does.
set -eu
cd "$(dirname "$0")" || exit 1
least=0.4
api=http://127.0.0.1:8081

./model.llamafile --server --nobrowser --host 127.0.0.1 --port 8081 --gpu disable >margins.log 2>&1 &
server=$!
trap 'kill "${server}" 2>/dev/null || true; wait "${server}" 2>/dev/null || true' EXIT
n=0
while ! curl -s -f -o /dev/null "${api}/health"; do
  n=$((n + 1))
  if [ "${n}" -ge 120 ]; then
    echo "margins: the server did not come up" >&2
    exit 1
  fi
  sleep 1
done

# measure FILE : leaves the distance of the question of FILE in the variable distance. The probabilities come from the
# plain prompt of the same question, so it fails when that prompt does not give the words of the chat request.
measure() {
  distance=
  rm -f chat.out plain.json plain.out # a failed step must not leave the question before to be read; set -e is off here
  curl -s -f -o chat.out "${api}/v1/chat/completions" -H 'Content-Type: application/json' -d "@$1" || return 1
  jq -f plain.jq "$1" >plain.json || return 1
  curl -s -f -o plain.out "${api}/completion" -H 'Content-Type: application/json' -d @plain.json || return 1
  if ! jq -n -e --slurpfile c chat.out --slurpfile p plain.out -f same.jq >/dev/null; then
    echo "margins: RED $1: the measured prompt does not give the answer of the chat request"
    return 1
  fi
  distance="$(jq -f distance.jq plain.out)" || return 1
}
far() { jq -n -e --argjson d "$1" --argjson least "${least}" '$d >= $least' >/dev/null; }

red=0
judge() {
  recorded="$(awk -v q="$1" '$1 == q { print $2 }' margins.tsv)"
  if [ -z "${recorded}" ]; then
    echo "margins: RED $1 has no row in margins.tsv"
    red=1
  elif ! measure "$1"; then
    red=1
  elif far "${distance}"; then
    echo "margins: $1 ${distance} (recorded ${recorded}, at least ${least})"
  else
    echo "margins: RED $1 ${distance} is under ${least}"
    red=1
  fi
}

sed -n 's/^ask //p' demo.sh >asked.txt
if [ ! -s asked.txt ]; then
  echo "margins: RED demo.sh asks nothing"
  exit 1
fi
while read -r question; do
  judge "${question}"
done <asked.txt

measure planted.json
if far "${distance}"; then
  echo "margins: RED the planted close choice was not seen (${distance})"
  red=1
else
  echo "margins: the planted close choice is seen (${distance})"
fi
# planted: both requests fail, called as judge calls it
api=http://127.0.0.1:1
if measure planted.json; then echo "margins: RED failed requests gave a measure"; red=1; fi
exit "${red}"

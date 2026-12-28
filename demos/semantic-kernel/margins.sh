#!/bin/sh
# No model runs in this demo, so there is no answer to measure (margins.tsv). This stays true only while demo.sh runs
# the demo with no network and try.py points the endpoint at its own server on 127.0.0.1; otherwise the check is red.
# Run in a copy of this folder where demo.sh has run, as ../check.sh does.
set -eu
cd "$(dirname "$0")" || exit 1

own='os.environ["AZURE_OPENAI_ENDPOINT"] = f"http://127.0.0.1:{server.server_port}"'
# no_model DIR : true when the only run of DIR has no network and the only endpoint is the stand-in
no_model() {
  [ "$(grep -c '^docker run ' "$1/demo.sh")" = 1 ] &&
    grep -q '^docker run --rm --network none ' "$1/demo.sh" &&
    [ "$(grep -c 'AZURE_OPENAI_ENDPOINT"\] = ' "$1/try.py")" = 1 ] &&
    grep -q -F -e "${own}" "$1/try.py" &&
    grep -q -F 'server = HTTPServer(("127.0.0.1", 0), StandIn)' "$1/try.py"
}

# planted: a copy with a network, and a copy with an endpoint elsewhere, must both be seen
mkdir -p planted/network planted/endpoint
sed 's/--network none/--network host/' demo.sh >planted/network/demo.sh
cp try.py planted/network/try.py
cp demo.sh planted/endpoint/demo.sh
sed 's|f"http://127.0.0.1:{server.server_port}"|"https://models.example.com"|' try.py >planted/endpoint/try.py
for case in network endpoint; do
  if no_model "planted/${case}"; then
    echo "margins: RED the planted ${case} was not seen"
    exit 1
  fi
done

if ! no_model .; then
  echo "margins: RED demo.sh or try.py can now reach a model: measure its answers here"
  exit 1
fi
echo "margins: no model runs: no network, and the endpoint is the stand-in of try.py"

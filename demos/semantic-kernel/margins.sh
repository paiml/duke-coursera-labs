#!/bin/sh
# No model runs here (margins.tsv): true only while demo.sh has no network and try.py points at its own 127.0.0.1
# server. The check is red when either changes. Run in a copy of this folder, as ../check.sh does.
set -eu
cd "$(dirname "$0")" || exit 1
own='os.environ["AZURE_OPENAI_ENDPOINT"] = f"http://127.0.0.1:{server.server_port}"'
# no_model DEMO TRY : true when the only run has no network and the only endpoint is the stand-in
no_model() {
  [ "$(grep -c '^docker run ' "$1")" = 1 ] && grep -q '^docker run --rm --network none ' "$1" &&
    [ "$(grep -c 'AZURE_OPENAI_ENDPOINT"\] = ' "$2")" = 1 ] && grep -q -F -e "${own}" "$2" &&
    grep -q -F 'server = HTTPServer(("127.0.0.1", 0), StandIn)' "$2"
}
# planted: a run with a network, and an endpoint elsewhere, must both be seen
sed 's/--network none/--network host/' demo.sh >planted.sh
sed 's|http://127.0.0.1:{|https://models.example.com/{|' try.py >planted.py
if no_model planted.sh try.py || no_model demo.sh planted.py; then
  echo "margins: RED a planted way to a model was not seen"
  exit 1
fi
if ! no_model demo.sh try.py; then
  echo "margins: RED demo.sh or try.py can now reach a model: measure its answers here"
  exit 1
fi
echo "margins: no model runs: no network, and the endpoint is the stand-in of try.py"

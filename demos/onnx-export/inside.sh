#!/bin/bash
# Inside the container: the old module is gone, Optimum exports, ONNX Runtime answers.
set -eu
cd /work || exit 1
pip install -q --no-cache-dir --root-user-action=ignore --disable-pip-version-check \
  --extra-index-url https://download.pytorch.org/whl/cpu \
  "torch==2.9.1+cpu" transformers==4.57.6 optimum==2.1.0 optimum-onnx==0.1.0 \
  onnx==1.20.0 onnxruntime==1.23.2 huggingface_hub==0.36.0 accelerate==1.11.0 >&2
newest="$(mktemp -d)"
python -m venv "${newest}"
"${newest}/bin/pip" install -q --disable-pip-version-check transformers==5.27.1 >&2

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
old() { "${newest}/bin/python" -c 'import transformers.onnx' 2>&1 | tail -n 1; }
export_model() {
  TRANSFORMERS_VERBOSITY=info optimum-cli export onnx --model model --task text-classification onnx \
    >"${newest}/export.log" 2>&1 || return 1
  grep -E "Validating|\[✓\]|saved at" "${newest}/export.log"
}
sizes() { du -h model/model.safetensors onnx/model.onnx; }

repo=distilbert/distilbert-base-uncased-finetuned-sst-2-english
rev=714eb0fa89d2f80546fda750413ed43d93601a13
hf download "${repo}" --revision "${rev}" --local-dir model --quiet \
  config.json model.safetensors tokenizer_config.json vocab.txt >/dev/null

run "python -c 'import transformers.onnx' 2>&1 | tail -n 1   # Transformers 5.27.1" old
run 'optimum-cli export onnx --model model --task text-classification onnx' export_model
run 'du -h model/model.safetensors onnx/model.onnx' sizes
answers() { python compare.py 2>&1 | grep -v device_discovery; }
run 'python compare.py' answers

#!/bin/sh
# The two runs of the Colab lessons, as far as they go on a normal CPU. In Colab, torch and transformers are
# already there and a GPU runtime runs them; here they are installed for the CPU, with the versions named below.
set -eu
cd "$(dirname "$0")" || exit 1
export HF_HUB_DISABLE_PROGRESS_BARS=1
speech=https://raw.githubusercontent.com/openai/whisper/86098128c0b4f24f0e2aa2994de830614b474227/tests/jfk.flac
curl -fsSL -o jfk.flac "${speech}"
printf '%s  jfk.flac\n' 63a4b1e4c1dc655ac70961ffbf518acd249df237e5a0152faae9a4a836949715 | sha256sum -c --quiet -
python3 -m venv .venv
.venv/bin/pip install -q torch==2.14.1 --index-url https://download.pytorch.org/whl/cpu >&2
.venv/bin/pip install -q -r requirements.txt >&2
printf '$ python transcribe.py\n'
.venv/bin/python transcribe.py
printf '\n$ python finetune.py\n'
.venv/bin/python finetune.py

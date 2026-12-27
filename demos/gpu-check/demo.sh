#!/bin/sh
# What can be proven without a GPU: the scripts start, and each one says clearly that there is none. This is not a run
# on a GPU; that one is in gpu-run.out, and nothing here compares with it.
set -eu
cd "$(dirname "$0")" || exit 1

# a machine without the NVIDIA driver: a PATH that holds only dirname, which run.sh needs before it looks for nvidia-smi
mkdir -p bare
ln -sf "$(command -v dirname)" bare/dirname
printf '$ env PATH="$PWD/bare" /bin/sh run.sh\n'
code=0
env PATH="${PWD}/bare" /bin/sh run.sh 2>&1 || code=$?
printf 'exit code %s\n\n' "${code}"
rm -f bare/dirname
rmdir bare

# PyTorch without a GPU: the build for the processor, and no card visible
python3 -m venv .venv
.venv/bin/pip install -q torch==2.14.1 --index-url https://download.pytorch.org/whl/cpu >&2
.venv/bin/pip install -q numpy==2.2.6 >&2
export CUDA_VISIBLE_DEVICES=
for script in check_torch.py busy.py; do
  printf '$ .venv/bin/python %s\n' "${script}"
  code=0
  .venv/bin/python "${script}" 2>&1 || code=$?
  printf 'exit code %s\n\n' "${code}"
done

# Speech to text and fine-tuning in Google Colab

Open `colab_gpu.ipynb` in Colab, choose a GPU (Runtime, Change runtime type) and run the cells.
`sh demo.sh` runs `transcribe.py` and `finetune.py` on a normal CPU with pinned versions; CI compares
what they print with `commands.out`. `gpu-run.out` is one recorded run on a machine with an NVIDIA card;
CI does not repeat it. The accuracy differs a little between a CPU and a GPU.

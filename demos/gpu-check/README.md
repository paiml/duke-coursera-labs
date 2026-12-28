# Where to get a GPU: is it there, and can Python use it

`run.sh` asks the NVIDIA driver for the card's name and memory, checks from PyTorch that the card is reached, and prints
its use each second while `busy.py` multiplies matrices. It needs a machine with an NVIDIA GPU:

    sh run.sh

`gpu-run.out` is what that printed in **one run on our own machine, on 2026-12-28, with one NVIDIA GeForce RTX 4090**.
The desktop draws on this card too, so the use is never zero, and an idle card runs at its slowest clock, so even that
small load reads high: watch the change, not the number.
The tests do not make those numbers again, and nothing compares with them.

The tests run `demo.sh` on a machine without a GPU. It proves only that the scripts start and that each one says
clearly that there is no GPU; `commands.out` is what it prints there.

    sh demo.sh

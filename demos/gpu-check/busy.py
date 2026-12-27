import time

import torch

if not torch.cuda.is_available():
    raise SystemExit("no NVIDIA GPU here: nothing to keep busy")

a = torch.rand(4000, 4000, device="cuda")
end = time.time() + 4
while time.time() < end:
    b = a @ a
    torch.cuda.synchronize()

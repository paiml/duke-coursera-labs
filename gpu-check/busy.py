import time

import torch

a = torch.rand(4000, 4000, device="cuda")
end = time.time() + 4
while time.time() < end:
    b = a @ a
    torch.cuda.synchronize()

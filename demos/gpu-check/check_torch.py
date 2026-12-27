import torch

print("cuda available:", torch.cuda.is_available())
if not torch.cuda.is_available():
    raise SystemExit("no NVIDIA GPU here: PyTorch would use the processor")
print("device:", torch.cuda.get_device_name(0))
a = torch.rand(4000, 4000, device="cuda")
b = a @ a
print("multiplied on:", b.device)

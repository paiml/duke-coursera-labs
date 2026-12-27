# The cells of the notebook that need no GPU, as one script. CI runs it on a CPU.
import torch
from transformers import pipeline

device = 0 if torch.cuda.is_available() else -1
print("device:", "GPU" if device == 0 else "CPU")
classify = pipeline(
    "text-classification",
    model="distilbert/distilbert-base-uncased-finetuned-sst-2-english",
    revision="714eb0fa89d2f80546fda750413ed43d93601a13",
    device=device,
)
for text in ["I love this course.", "The video froze again."]:
    result = classify(text)[0]
    print(f"{text} -> {result['label']} {result['score']:.3f}")

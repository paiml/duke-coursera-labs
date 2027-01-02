"""Ask the PyTorch model and the ONNX file the same two questions."""

import onnxruntime
import torch
from optimum.onnxruntime import ORTModelForSequenceClassification
from transformers import AutoModelForSequenceClassification, AutoTokenizer

options = onnxruntime.SessionOptions()
options.intra_op_num_threads = 4  # a fixed number: a container may not see every core
tokenizer = AutoTokenizer.from_pretrained("model")
original = AutoModelForSequenceClassification.from_pretrained("model")
exported = ORTModelForSequenceClassification.from_pretrained("onnx", session_options=options)

sentences = ["This film was a joy to watch.", "The plot made no sense at all."]
batch = tokenizer(sentences, padding=True, return_tensors="pt")
with torch.no_grad():
    before = original(**batch).logits
after = exported(**batch).logits

for text, row in zip(sentences, after):
    label = exported.config.id2label[int(row.argmax())]
    print(f"{label:8}  {text}")
print(f"largest difference between the two: {(before - after).abs().max().item():.6f}")

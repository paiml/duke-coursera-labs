# Fine-tune a pretrained model on our own examples, and measure it before and after.
import numpy as np
import torch
from datasets import load_dataset
from transformers import AutoModelForSequenceClassification, AutoTokenizer
from transformers import PrinterCallback, Trainer, TrainingArguments, set_seed

set_seed(42)
name = "distilbert/distilbert-base-uncased"
rev = "12040accade4e8a0f71eabdb258fecc2e7e948be"
data = load_dataset("cornell-movie-review-data/rotten_tomatoes",
                    revision="aa13bc287fa6fcab6daf52f0dfb9994269ffea28")
train = data["train"].shuffle(seed=42).select(range(400))
test = data["test"].shuffle(seed=42).select(range(200))

tokenizer = AutoTokenizer.from_pretrained(name, revision=rev)


def tokenize(batch):
    return tokenizer(batch["text"], truncation=True, padding="max_length", max_length=64)


train = train.map(tokenize, batched=True)
test = test.map(tokenize, batched=True)
model = AutoModelForSequenceClassification.from_pretrained(name, revision=rev, num_labels=2)


def accuracy(pred):
    return {"accuracy": float(np.mean(pred.predictions.argmax(axis=1) == pred.label_ids))}


args = TrainingArguments("out", num_train_epochs=2, per_device_train_batch_size=16,
                         report_to="none", save_strategy="no", disable_tqdm=True)
trainer = Trainer(model=model, args=args, train_dataset=train, eval_dataset=test,
                  compute_metrics=accuracy)
trainer.remove_callback(PrinterCallback)
print("device:", "GPU" if torch.cuda.is_available() else "CPU")
print(f"examples to learn from: {len(train)}, to measure with: {len(test)}")
print(f"accuracy before: {trainer.evaluate()['eval_accuracy']:.2f}")
trainer.train()
print(f"accuracy after: {trainer.evaluate()['eval_accuracy']:.2f}")

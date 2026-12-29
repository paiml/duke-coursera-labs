"""How sure the model is of its summary of text.txt: the smallest distance, over all tokens, between the chosen
token's probability and the next one's. Not part of the Space; inside.sh runs it for the repo's check."""

from pathlib import Path

import torch

from app import generator, summarize

text = Path("text.txt").read_text(encoding="utf-8")
tokenizer, model = generator.tokenizer, generator.model
messages = [{"role": "user", "content": f"Sum up the text below in one short sentence.\n\n{text}"}]
ids = tokenizer.apply_chat_template(messages, add_generation_prompt=True, return_tensors="pt", return_dict=True)
out = model.generate(**ids, max_new_tokens=200, do_sample=False, output_scores=True, return_dict_in_generate=True)
answer = tokenizer.decode(out.sequences[0][ids["input_ids"].shape[1]:], skip_special_tokens=True)
# the tokens measured here must be the ones the app answers with
if answer != summarize(text):
    raise SystemExit("margins.py: the measured prompt does not give the app's answer")
tops = [torch.softmax(score[0], dim=-1).topk(2).values for score in out.scores]
print(f"{min(float(top[0] - top[1]) for top in tops):.3f}")

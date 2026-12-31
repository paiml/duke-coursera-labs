"""A summary Space: a small chat model is asked for the summary."""

import gradio as gr
import spaces
import torch
from transformers import pipeline

MODEL = "Qwen/Qwen2.5-0.5B-Instruct"
REVISION = "7ae557604adf67be50417f59c2c2f167def9a775"
DEVICE = "cuda" if torch.cuda.is_available() else "cpu"

# float32: the model is stored as bfloat16, whose math differs between processors enough to change an answer
generator = pipeline("text-generation", model=MODEL, revision=REVISION, device=DEVICE, dtype=torch.float32)


@spaces.GPU
def summarize(text):
    messages = [{"role": "user", "content": f"Sum up the text below in one short sentence.\n\n{text}"}]
    answer = generator(messages, max_new_tokens=200, do_sample=False, return_full_text=True)
    return answer[0]["generated_text"][-1]["content"]


demo = gr.Interface(fn=summarize, inputs=gr.Textbox(lines=8), outputs=gr.Textbox())

if __name__ == "__main__":
    demo.launch()

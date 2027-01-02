"""A summarizer with a web page: a pretrained model from the Hub behind a Gradio interface."""
import gradio as gr
import spaces
import torch
from transformers import AutoModelForSeq2SeqLM, AutoTokenizer

NAME = "sshleifer/distilbart-cnn-6-6"
REV = "d2fde4ca965ba893255479612e4b801aa6500029"
tokenizer = AutoTokenizer.from_pretrained(NAME, revision=REV)
model = AutoModelForSeq2SeqLM.from_pretrained(NAME, revision=REV)
model.to("cuda" if torch.cuda.is_available() else "cpu")


@spaces.GPU  # on ZeroGPU this asks for a graphics card for one call; elsewhere it does nothing
def summarize(text):
    batch = tokenizer(text, return_tensors="pt", truncation=True).to(model.device)
    output = model.generate(**batch, max_new_tokens=130, num_beams=4, do_sample=False)
    return tokenizer.decode(output[0], skip_special_tokens=True)


demo = gr.Interface(fn=summarize, inputs=gr.Textbox(lines=8, label="text"),
                    outputs=gr.Textbox(label="summary"), title="Summarize a text",
                    api_name="summarize")

if __name__ == "__main__":
    demo.launch()

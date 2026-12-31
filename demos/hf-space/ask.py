"""Start the Space's own app and ask it once, the way a visitor would."""

from pathlib import Path

from gradio_client import Client

from app import demo

text = Path("text.txt").read_text(encoding="utf-8")
_, url, _ = demo.launch(prevent_thread_lock=True, quiet=True)
answer = Client(url, verbose=False).predict(text, api_name="/summarize")
print("in :", len(text.split()), "words")
print("out:", len(answer.split()), "words")
print(answer)
demo.close()

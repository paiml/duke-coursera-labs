"""A small web service: the words of a text that carry its meaning."""

from pathlib import Path

from fastapi import FastAPI

app = FastAPI(title="keywords")
STOPWORDS = Path(__file__).with_name("stopwords.txt")


@app.get("/health")
def health():
    """The load balancer asks this."""
    return {"status": "ok"}


@app.get("/keywords")
def keywords(text: str):
    """Every word of the text once, without the words of the stop list."""
    stop = set(STOPWORDS.read_text().split())
    words = (word.strip(".,!?").lower() for word in text.split())
    found = [word for word in dict.fromkeys(words) if word and word not in stop]
    print(f"keywords: {len(found)}", flush=True)
    return {"keywords": found}

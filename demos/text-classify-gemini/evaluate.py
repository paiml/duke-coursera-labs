"""Measure a classifier on labelled examples. Without arguments it measures a keyword rule, with --gemini the model."""

import csv
import sys
from collections import Counter
from pathlib import Path

from labels import LABELS

WORDS = {
    "charged": "billing",
    "invoice": "billing",
    "card": "billing",
    "bill": "billing",
    "payment": "billing",
    "crashes": "bug",
    "nothing": "bug",
    "not load": "bug",
    "freezes": "bug",
}


def keywords(text):
    """The label of the first word of the list that is in the text; praise if none is."""
    return next((label for word, label in WORDS.items() if word in text.lower()), "praise")


def examples():
    """The labelled messages beside this file."""
    with open(Path(__file__).with_name("messages.csv"), newline="") as file:
        return [(row["text"], row["label"]) for row in csv.DictReader(file)]


def table(pairs):
    """True label down, answer across."""
    seen = Counter(pairs)
    print(f"{'true':>8}" + "".join(f"{label:>9}" for label in LABELS))
    for truth in LABELS:
        print(f"{truth:>8}" + "".join(f"{seen[truth, got]:>9}" for got in LABELS))


def evaluate(predict):
    """Print the share of right answers, the table and each miss."""
    answers = [(text, truth, predict(text)) for text, truth in examples()]
    misses = [answer for answer in answers if answer[1] != answer[2]]
    print(f"accuracy {len(answers) - len(misses)}/{len(answers)}")
    table((truth, got) for _, truth, got in answers)
    for text, truth, got in misses:
        print(f"missed: {text!r} is {truth}, not {got}")


if __name__ == "__main__":
    if "--gemini" in sys.argv:
        from classify import classify

        evaluate(classify)
    else:
        evaluate(keywords)

"""The only answers the model may give."""

import json
from typing import Literal

from pydantic import BaseModel

LABELS = ("billing", "bug", "praise")


class Answer(BaseModel):
    label: Literal["billing", "bug", "praise"]


if __name__ == "__main__":
    print(json.dumps(Answer.model_json_schema()["properties"]["label"]))

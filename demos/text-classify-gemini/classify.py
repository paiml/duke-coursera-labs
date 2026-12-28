"""One message in, one of the labels out. Needs an API key in GEMINI_API_KEY and the network."""

from google import genai

from labels import Answer

MODEL = "gemini-helium"
TASK = "Classify the message of a customer. Answer with one label: billing, bug or praise.\n\n"


def classify(text, client=None):
    """The label Gemini picks, checked against the list."""
    client = client or genai.Client()
    interaction = client.interactions.create(
        model=MODEL,
        input=TASK + text,
        response_format={"type": "text", "mime_type": "application/json", "schema": Answer.model_json_schema()},
    )
    return Answer.model_validate_json(interaction.output_text).label

"""Ask a deployed model through the Azure OpenAI v1 address."""

import os

from openai import OpenAI


def ask(question, effort="low"):
    endpoint = os.environ["AZURE_OPENAI_ENDPOINT"].rstrip("/")
    with OpenAI(
        base_url=endpoint + "/openai/v1/",
        api_key=os.environ["AZURE_OPENAI_API_KEY"],
    ) as client:
        response = client.responses.create(
            model=os.environ["AZURE_OPENAI_DEPLOYMENT"],
            instructions="Answer in one short sentence.",
            input=question,
            reasoning={"effort": effort},
            max_output_tokens=200,
        )
        return response.output_text


if __name__ == "__main__":
    print(ask("What is a model deployment?"))

"""One prompt function and one plugin with the current Semantic Kernel."""

import asyncio
import os

from openai import AsyncOpenAI
from semantic_kernel import Kernel
from semantic_kernel.connectors.ai import FunctionChoiceBehavior
from semantic_kernel.connectors.ai.open_ai import (
    OpenAIChatCompletion,
    OpenAIChatPromptExecutionSettings,
)
from semantic_kernel.functions import KernelArguments, kernel_function


class Stock:
    @kernel_function(description="How many of an item are in stock.")
    def count(self, item: str) -> int:
        print(f"  python ran count({item!r})")
        return 7


async def main():
    client = AsyncOpenAI(
        base_url=os.environ["AZURE_OPENAI_ENDPOINT"] + "/openai/v1/",
        api_key=os.environ["AZURE_OPENAI_API_KEY"],
    )
    kernel = Kernel()
    kernel.add_service(
        OpenAIChatCompletion(
            ai_model_id=os.environ["AZURE_OPENAI_DEPLOYMENT"], async_client=client
        )
    )
    kernel.add_plugin(Stock(), plugin_name="stock")

    slogan = kernel.add_function(
        plugin_name="writer", function_name="slogan", prompt="A slogan for {{$thing}}."
    )
    print("prompt function:", await kernel.invoke(slogan, thing="a lamp shop"))

    settings = OpenAIChatPromptExecutionSettings(
        function_choice_behavior=FunctionChoiceBehavior.Auto(),
        extra_body={"reasoning_effort": "none"},  # the field itself refuses "none"
    )
    answer = await kernel.invoke_prompt(
        "How many lamps are in stock?", arguments=KernelArguments(settings=settings)
    )
    print("with a plugin:", answer)


if __name__ == "__main__":
    asyncio.run(main())

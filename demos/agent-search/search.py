"""One question to an Agent Search app, with a summary and citations turned on.

Without --send it only builds the request and prints it. With --send it needs PROJECT, ENGINE,
credentials and the network. The library still carries the older name of the service.
"""

import os
import sys

from google.cloud import discoveryengine_v1 as discoveryengine


def request(project, engine, question):
    """The request for one question."""
    config = f"projects/{project}/locations/global/collections/default_collection/engines/{engine}"
    spec = discoveryengine.SearchRequest.ContentSearchSpec
    return discoveryengine.SearchRequest(
        serving_config=f"{config}/servingConfigs/default_search",
        query=question,
        page_size=3,
        content_search_spec=spec(
            summary_spec=spec.SummarySpec(summary_result_count=3, include_citations=True),
        ),
    )


if __name__ == "__main__":
    asked = request(
        os.environ.get("PROJECT", "my-project"),
        os.environ.get("ENGINE", "my-search-app"),
        "What does this company sell?",
    )
    if "--send" in sys.argv:
        answer = discoveryengine.SearchServiceClient().search(asked)
        print(answer.summary.summary_text)
        for result in answer.results:
            print(result.document.derived_struct_data.get("link", result.document.name))
    else:
        print(discoveryengine.SearchRequest.to_json(asked, always_print_fields_with_no_presence=False))

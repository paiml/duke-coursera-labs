"""Say what a built template will create."""

import json
import sys

template = json.load(sys.stdin)
resources = template["resources"]
for item in resources.values() if isinstance(resources, dict) else resources:
    print("creates:", item["type"].removeprefix("Microsoft.CognitiveServices/"))
    model = (item.get("properties") or {}).get("model")
    if model:
        print("  model:", model["format"], model["name"], model["version"])
        print("  type: ", item["sku"]["name"])

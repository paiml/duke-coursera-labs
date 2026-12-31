"""Read the job and data files and check their form, without a workspace."""

import logging
import re
from pathlib import Path

from azure.ai.ml import load_data, load_job
from marshmallow import ValidationError

logging.disable(logging.WARNING)  # the library notes its experimental classes

job = load_job("job.yml")
data = load_data("data.yml")
print("job:", job.type, "on", job.compute)
print("data:", data.name, data.type)

# The same job with one word spelled wrong.
broken = Path("job.yml").read_text(encoding="utf-8").replace("compute:", "computer:")
Path("broken.yml").write_text(broken, encoding="utf-8")
try:
    load_job("broken.yml")
except ValidationError as error:
    # the message is nested JSON text; the field name stands before "Unknown field"
    field = re.search(r'(\w+)\\*": \[(?:\\n|\s)*\\*"Unknown field', str(error))
    print("refused: unknown field", field.group(1) if field else "(not named)")
finally:
    Path("broken.yml").unlink()

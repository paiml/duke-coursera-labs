"""Run both Spark notebooks on three small files, and ask for the clients with a debt.

Use: spark-submit run.py NOTEBOOK_FOLDER, in an empty folder
"""

import json
import sys
from pathlib import Path

from pyspark.sql import SparkSession

folder = Path(sys.argv[1]).resolve()
Path("data").mkdir()
Path("data/accounts.csv").write_text("account_number,balance\na1,100\na2,50\na3,10\n")
people = [("Ada", "King", "a1"), ("Alan", "Hall", "a2"), ("Grace", "Moore", "a3")]
with open("data/clients.json", "w", encoding="utf-8") as clients_file:
    for first, last, number in people:
        row = {"first_name": first, "last_name": last, "account_number": number}
        clients_file.write(json.dumps(row) + "\n")
session = SparkSession.builder.getOrCreate()
moves = [("a1", -20.0), ("a2", -30.0), ("a2", -40.0), ("a3", 5.0)]
session.createDataFrame(moves, ["account_number", "amount"]).write.parquet(
    "data/transactions.parquet"
)


def fences(cells):
    """The code that the instructions ask the learner to type, one block per cell."""
    for cell in cells:
        if cell["cell_type"] == "markdown" and "```" in "".join(cell["source"]):
            yield "".join(cell["source"]).split("```")[1]


for name in ("Introducing Dataframes", "PySpark Dataframes"):
    notebook = json.loads((folder / (name + ".ipynb")).read_text(encoding="utf-8"))["cells"]
    if name.startswith("Introducing"):
        steps = list(fences(notebook))
        empty = [cell for cell in notebook if cell["cell_type"] == "code"]
        assert len(steps) == 14 and len(empty) == 14, "each step has a cell to type into"
    else:
        steps = ["".join(cell["source"]) for cell in notebook if cell["cell_type"] == "code"]
    space = {}
    for step in steps:
        exec(step, space)  # pylint: disable=exec-used
    debtors = [(row.first_name, row.new_balance) for row in space["clients"].collect()]
    assert debtors == [("Alan", -20.0)], debtors
    print("ok facts:", name)

"""A Delta table on local disk: a log of commits, checks on write, and the older versions."""
import os

import pyarrow as pa
from deltalake import DeltaTable, __version__, write_deltalake


def rows(ids, amounts):
    return pa.table({"id": pa.array(ids, pa.int64()), "amount": pa.array(amounts, pa.int64())})


def say(line):
    print(line)


def refused(write):
    try:
        write()
    except Exception as error:  # the message differs by the check that said no
        print("refused:", str(error).splitlines()[0][:96])
        return
    raise SystemExit("this write must be refused")


print("deltalake", __version__)
say("write_deltalake('sales', rows([1, 2], [30, 45]))")
write_deltalake("sales", rows([1, 2], [30, 45]))
say("write_deltalake('sales', rows([3], [25]), mode='append')")
write_deltalake("sales", rows([3], [25]), mode="append")

say("write a text into the number column")
bad = pa.table({"id": [4], "amount": ["ten"]})
refused(lambda: write_deltalake("sales", bad, mode="append"))

table = DeltaTable("sales")
say("table.alter.add_constraint({'positive': 'amount > 0'})")
table.alter.add_constraint({"positive": "amount > 0"})
say("write_deltalake('sales', rows([5], [-10]), mode='append')")
refused(lambda: write_deltalake("sales", rows([5], [-10]), mode="append"))

table = DeltaTable("sales")
say("table.version(), table rows")
print(table.version(), table.to_pyarrow_table(engine="datafusion").num_rows)
say("table.history()")
for entry in reversed(list(table.history())):
    print(entry["version"], entry["operation"])
say("DeltaTable('sales', version=0).to_pyarrow_table(engine='datafusion').to_pydict()")
print(DeltaTable("sales", version=0).to_pyarrow_table(engine="datafusion").to_pydict())
say("os.listdir('sales/_delta_log')")
for name in sorted(n for n in os.listdir("sales/_delta_log") if n.endswith(".json")):
    print(name)

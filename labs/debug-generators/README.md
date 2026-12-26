# Debug a generator with pdb

Set a breakpoint on line 14 and step through the generator. It keeps its state between two calls.

## Run

```bash
python3 -m pdb debug.py
```

Python 3.8 or later.

| file | |
|---|---|
| `debug.py` | The generator and a loop that asks it five times. |

---

<sub>Generated — do not edit by hand. Edit `debug-generators/example.toml` and re-render.</sub>

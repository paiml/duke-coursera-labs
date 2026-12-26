# Flask change microservice

The test in test_app.py is wrong on purpose. Run it, read the failure, and repair the expected value. The code in app.py is right.

## Run

```bash
make install && make run
```

Python 3.8 or later. Open http://127.0.0.1:5000/change/1/34 when the app runs.

| file | |
|---|---|
| `app.py` | The microservice. |
| `test_app.py` | One test that is wrong on purpose. |

---

<sub>Generated — do not edit by hand. Edit `flask-change-microservice/example.toml` and re-render.</sub>

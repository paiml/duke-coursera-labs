# MLflow project, registry and serving

First run make explore. Then use three terminals: make server, make register followed by make serve, and ./serve/ask.sh. Run make explore again with -P max_errors=1 in the command to see a check that fails.

## Run

```bash
make install && make explore
```

Python 3.8 to 3.12.

| file | |
|---|---|
| `exploratory/MLproject` | The project: one entry point with parameters. |
| `exploratory/validate.py` | Checks a CSV file and logs metrics. |
| `register/register_model.py` | Trains, logs and registers a model, and sets the alias champion. |
| `serve/ask.sh` | Sends one wine to the served model. |

---

<sub>Generated — do not edit by hand. Edit `mlflow-project/example.toml` and re-render.</sub>

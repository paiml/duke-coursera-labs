# Flask machine learning microservice

Change one value in make_predict.sh, for example RM, and ask again. The price must change. The data is the 1978 Boston housing set without its column B, which encoded race.

## Run

```bash
make install && make run
```

Python 3.8 to 3.11. Ask for a price in a second terminal with ./make_predict.sh.

| file | |
|---|---|
| `train.py` | Trains the model and saves it. |
| `app.py` | The microservice. |
| `make_predict.sh` | Sends one house to the service. |
| `housing.csv` | 506 houses, five features and the price. |

---

<sub>Generated — do not edit by hand. Edit `flask-ml-azure-serverless/example.toml` and re-render.</sub>

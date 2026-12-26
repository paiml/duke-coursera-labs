# Load test a Flask service with Locust

Run the service in one terminal and Locust in a second one. Then open port 8089 and start two users against http://127.0.0.1:5000.

## Run

```bash
make install && make run
```

Python 3.8 or later. Docker is optional.

| file | |
|---|---|
| `app.py` | The service under test. |
| `locustfile.py` | The simulated visitor. |
| `Dockerfile` | The same service in a container. |
| `run_docker.sh` | Build and run the container. |

---

<sub>Generated — do not edit by hand. Edit `docker-flask-locust/example.toml` and re-render.</sub>

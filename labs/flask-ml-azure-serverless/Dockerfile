FROM python:3.8.20-slim-bookworm@sha256:1d52838af602b4b5a831beb13a0e4d073280665ea7be7f69ce2382f29c5a613f

WORKDIR /app

COPY requirements.txt /app/
RUN python3 -m pip install --no-cache-dir -r requirements.txt

COPY app.py train.py housing.csv /app/
RUN python3 train.py

RUN useradd --create-home learner
USER learner

EXPOSE 5000
HEALTHCHECK --interval=30s --timeout=3s CMD ["python3", "-c", "import urllib.request; urllib.request.urlopen('http://127.0.0.1:5000/')"]

CMD ["python3", "-m", "flask", "--app", "app", "run", "--host", "0.0.0.0", "--port", "5000"]

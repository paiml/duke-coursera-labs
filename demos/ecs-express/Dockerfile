FROM python:3.14.11-slim-trixie
ARG VERSION=1
ENV VERSION=${VERSION} PYTHONUNBUFFERED=1
WORKDIR /app
COPY app.py .
RUN useradd --no-create-home app
USER app
EXPOSE 8080
CMD ["python", "app.py"]

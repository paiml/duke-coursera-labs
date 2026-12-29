FROM python:3.12.16-bookworm
RUN pip install --no-cache-dir --root-user-action=ignore --disable-pip-version-check "apache-airflow==3.4.1" \
  --constraint "https://raw.githubusercontent.com/apache/airflow/constraints-3.4.1/constraints-3.12.txt"
ENV AIRFLOW_HOME=/root/airflow AIRFLOW__CORE__LOAD_EXAMPLES=False AIRFLOW__CORE__DAGS_FOLDER=/demo/dags
COPY dags /demo/dags
COPY Dockerfile inside.sh wait.sh log-lines.pat health.pat title.pat ready.pat task.pat /demo/

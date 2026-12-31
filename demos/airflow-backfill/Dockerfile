FROM python:3.12.16-bookworm
# PostgreSQL, not the SQLite file Airflow makes by default: SQLite takes one writer at a time, so a backfill that is
# made while the scheduler writes is refused at once ("database is locked") and nothing of it is kept
RUN apt-get update && apt-get install -y --no-install-recommends postgresql && rm -rf /var/lib/apt/lists/* \
    && pg_conftool 15 main set port 55432 \
    && pg_ctlcluster 15 main start \
    && su postgres -c "psql -q -c \"CREATE ROLE airflow LOGIN PASSWORD 'airflow'\" -c 'CREATE DATABASE airflow OWNER airflow'" \
    && pg_ctlcluster 15 main stop
RUN pip install --no-cache-dir --root-user-action=ignore --disable-pip-version-check "apache-airflow[postgres]==3.4.1" \
  --constraint "https://raw.githubusercontent.com/apache/airflow/constraints-3.4.1/constraints-3.12.txt"
ENV AIRFLOW_HOME=/root/airflow AIRFLOW__CORE__LOAD_EXAMPLES=False AIRFLOW__CORE__DAGS_FOLDER=/demo/dags \
    AIRFLOW__DATABASE__SQL_ALCHEMY_CONN=postgresql+psycopg2://airflow:airflow@127.0.0.1:55432/airflow
COPY dags /demo/dags
COPY Dockerfile inside.sh wait.sh log-lines.pat health.pat title.pat ready.pat task.pat /demo/

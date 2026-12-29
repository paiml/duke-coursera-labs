"""Two tasks, one after the other, once for every day."""
from datetime import datetime

from airflow.providers.standard.operators.python import PythonOperator
from airflow.sdk import DAG


def say_hi(who):
    print(f"Hi {who}")


with DAG("daily_hello", schedule="@daily", start_date=datetime(2026, 1, 1), catchup=False) as dag:
    task1 = PythonOperator(task_id="first_task", python_callable=say_hi, op_kwargs={"who": "Carol"})
    task2 = PythonOperator(task_id="second_task", python_callable=say_hi, op_kwargs={"who": "back at you!"})

    task1 >> task2

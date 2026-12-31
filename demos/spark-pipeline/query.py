"""Run query.sql on a Databricks SQL warehouse. Needs an account; demo.sh does not run this file."""
import os
from pathlib import Path

from databricks import sql

with sql.connect(server_hostname=os.environ["DATABRICKS_SERVER_HOSTNAME"],
                 http_path=os.environ["DATABRICKS_HTTP_PATH"],
                 access_token=os.environ["DATABRICKS_TOKEN"]) as connection:
    with connection.cursor() as cursor:
        cursor.execute(Path("query.sql").read_text())
        for row in cursor.fetchall():
            print(row)

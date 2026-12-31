# Airflow generates a random admin password on every standalone first run.
s|^\(Simple auth manager \| Password for user 'admin': \)[^ ]*$|\1<password>|

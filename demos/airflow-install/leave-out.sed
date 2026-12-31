# airflow standalone generates a new admin password on every run
s/^\(Simple auth manager | Password for user 'admin': \)[^ ]\{1,\}$/\1<password>/

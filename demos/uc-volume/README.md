# Read a file by its path: the same Spark code for a Unity Catalog volume and a folder

In a Databricks workspace, upload `visits.csv` to a volume and run the body of `read_volume.py` in a
notebook. On your own machine `demo.sh` runs the same code on local Spark, with this folder as the path,
then reads the same file with pandas and with SQL (`visits.sql`).

    sh demo.sh

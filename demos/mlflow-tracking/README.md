# MLflow tracking: four runs, the best one, and autologging

`track.py` logs one parameter and one metric for four runs and asks MLflow for the best. `autolog.py`
lets MLflow log a run by itself. The same calls work in a Databricks notebook; here the runs are stored
in `mlflow.db` in this folder.

    sh demo.sh

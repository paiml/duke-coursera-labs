"""Track four training runs with MLflow, then ask for the best one.

In a Databricks notebook the tracking server is already set, so set_tracking_uri is not needed there.
"""

import mlflow

from wine import model, split

mlflow.set_tracking_uri("sqlite:///mlflow.db")
mlflow.set_experiment("wine")
x_train, x_test, y_train, y_test = split()

for strength in (0.0001, 0.001, 0.01, 1.0):
    with mlflow.start_run(run_name=f"C={strength}"):
        trained = model(strength).fit(x_train, y_train)
        mlflow.log_param("C", strength)
        mlflow.log_metric("accuracy", round(trained.score(x_test, y_test), 3))

runs = mlflow.search_runs(order_by=["metrics.accuracy DESC", "params.C ASC"])
print(runs[["params.C", "metrics.accuracy"]].to_string(index=False))

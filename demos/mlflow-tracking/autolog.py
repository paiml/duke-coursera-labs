"""One line logs the rest. On Databricks serverless compute you have to write this line yourself."""

import mlflow

from wine import model, split

mlflow.set_tracking_uri("sqlite:///mlflow.db")
mlflow.set_experiment("wine")
x_train, _, y_train, _ = split()

mlflow.sklearn.autolog(log_models=False)
with mlflow.start_run(run_name="autolog") as run:
    model(1.0).fit(x_train, y_train)

logged = mlflow.get_run(run.info.run_id).data
print(len(logged.params), "parameters logged")
for name in sorted(logged.metrics):
    print(name)

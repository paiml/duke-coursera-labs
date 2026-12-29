"""Send the job and the model to a real workspace. This needs an Azure account."""

from azure.ai.ml import MLClient, load_data, load_job
from azure.ai.ml.constants import AssetTypes
from azure.ai.ml.entities import Model
from azure.identity import DefaultAzureCredential

ml_client = MLClient.from_config(credential=DefaultAzureCredential())
ml_client.data.create_or_update(load_data("data.yml"))
job = ml_client.jobs.create_or_update(load_job("job.yml"))
print("studio:", job.studio_url)

model = Model(path="data", name="holiday-model", type=AssetTypes.CUSTOM_MODEL)
ml_client.models.create_or_update(model)

workspace = ml_client.workspaces.get(ml_client.workspace_name)
print("MLflow tracking URI:", workspace.mlflow_tracking_uri)

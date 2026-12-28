"""The same job written in Python, and a model entry, both built on your own machine."""

from azure.ai.ml import Input, command
from azure.ai.ml.constants import AssetTypes
from azure.ai.ml.entities import Model

job = command(
    code="./src",
    command="python count.py --data ${{inputs.holidays}}",
    inputs={"holidays": Input(type=AssetTypes.URI_FOLDER, path="data")},
    environment="azureml://registries/azureml/environments/sklearn-1.5/labels/latest",
    compute="cpu-cluster",
)
model = Model(path="data", name="holiday-model", type=AssetTypes.CUSTOM_MODEL)
print("job command:", job.command)
print("job compute:", job.compute)
print("model:", model.name, model.type)

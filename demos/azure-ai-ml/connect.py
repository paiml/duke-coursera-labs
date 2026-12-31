"""Make a client for a workspace. Nothing is sent until the first call."""

from azure.ai.ml import MLClient
from azure.identity import DefaultAzureCredential

ml_client = MLClient.from_config(credential=DefaultAzureCredential())
print("workspace:", ml_client.workspace_name)
print("resource group:", ml_client.resource_group_name)

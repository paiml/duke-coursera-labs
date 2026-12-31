"""Fetch the public holidays open dataset straight from storage, without an account."""

from pathlib import Path

from azure.storage.blob import ContainerClient

container = ContainerClient(
    "https://azureopendatastorage.blob.core.windows.net", "holidaydatacontainer"
)
Path("data").mkdir(exist_ok=True)
for blob in container.list_blobs(name_starts_with="Processed/"):
    if blob.name.endswith(".parquet"):
        target = Path("data") / "holidays.parquet"
        target.write_bytes(container.download_blob(blob.name).readall())
        print("file:", blob.name)
        print("downloaded:", blob.size, "bytes")
        print("written in storage:", blob.last_modified.date())

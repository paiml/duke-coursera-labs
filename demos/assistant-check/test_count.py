# The same test for every answer. moto plays S3 in memory, so no account is needed.
import importlib
import os

import boto3
from moto import mock_aws

count_objects = importlib.import_module(os.environ.get("ANSWER", "all_pages")).count_objects


@mock_aws
def test_counts_all_1500_objects():
    s3 = boto3.client("s3", region_name="us-east-1")
    s3.create_bucket(Bucket="reports")
    for number in range(1500):
        s3.put_object(Bucket="reports", Key=f"file-{number}", Body=b"x")
    assert count_objects(s3, "reports") == 1500

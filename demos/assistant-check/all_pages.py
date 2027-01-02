# the answer to keep: S3 returns at most 1,000 names per request, so read every page
import boto3
import click


def count_objects(s3, bucket):
    pages = s3.get_paginator("list_objects_v2").paginate(Bucket=bucket)
    return sum(page["KeyCount"] for page in pages)


@click.command()
def main():
    """Print every bucket and its number of objects."""
    s3 = boto3.client("s3")
    for bucket in s3.list_buckets()["Buckets"]:
        click.echo(f"{bucket['Name']}: {count_objects(s3, bucket['Name'])}")


if __name__ == "__main__":
    main()

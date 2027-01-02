# a first answer: one request, then count what came back
def count_objects(s3, bucket):
    reply = s3.list_objects_v2(Bucket=bucket)
    return reply["KeyCount"]

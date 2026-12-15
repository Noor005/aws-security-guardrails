import boto3
import json
import os
import time
from botocore.exceptions import ClientError

s3 = boto3.client("s3")

REQUIRED_CONTROLS = {
    "BlockPublicAcls": True,
    "IgnorePublicAcls": True,
    "BlockPublicPolicy": True,
    "RestrictPublicBuckets": True
}

def lambda_handler(event, context):
    start = time.perf_counter()

    bucket = event.get("detail", {}).get(
        "requestParameters", {}
    ).get("bucketName")

    allowed = os.environ.get("ALLOWED_BUCKETS", "").split(",")

    if not bucket or bucket not in allowed:
        return {"status": "SKIPPED"}

    try:
        current = s3.get_public_access_block(
            Bucket=bucket
        )["PublicAccessBlockConfiguration"]
    except ClientError as error:
        if error.response["Error"]["Code"] == "NoSuchPublicAccessBlockConfiguration":
            current = {}
        else:
            raise

    if current == REQUIRED_CONTROLS:
        return {"status": "COMPLIANT"}

    s3.put_public_access_block(
        Bucket=bucket,
        PublicAccessBlockConfiguration=REQUIRED_CONTROLS
    )

    verified = s3.get_public_access_block(
        Bucket=bucket
    )["PublicAccessBlockConfiguration"]

    result = {
        "bucket": bucket,
        "status": "REMEDIATED" if verified == REQUIRED_CONTROLS else "FAILED",
        "before": current,
        "after": verified,
        "processing_seconds": round(time.perf_counter() - start, 3)
    }

    print(json.dumps(result))
    return result

resource "aws_cloudwatch_event_rule" "s3_drift" {
  name        = "security-guardrails-s3-drift"
  description = "Detect changes to S3 public access protections"

  event_pattern = jsonencode({
    source      = ["aws.s3"]
    detail-type = ["AWS API Call via CloudTrail"]
    detail = {
      eventSource = ["s3.amazonaws.com"]
      eventName = [
        "PutBucketPublicAccessBlock",
        "DeleteBucketPublicAccessBlock"
      ]
      requestParameters = {
        bucketName = [
          for bucket in aws_s3_bucket.environment :
          bucket.id
        ]
      }
    }
  })
}

resource "aws_cloudwatch_event_target" "remediation" {
  rule      = aws_cloudwatch_event_rule.s3_drift.name
  target_id = "S3SecurityRemediation"
  arn       = aws_lambda_function.remediation.arn
}

resource "aws_lambda_permission" "eventbridge" {
  statement_id  = "AllowEventBridgeInvocation"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.remediation.function_name
  principal     = "events.amazonaws.com"
  source_arn    = aws_cloudwatch_event_rule.s3_drift.arn
}

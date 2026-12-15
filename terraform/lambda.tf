resource "aws_iam_role" "remediation" {
  name = "security-guardrails-remediation-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "lambda.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy" "remediation" {
  name = "scoped-s3-remediation"
  role = aws_iam_role.remediation.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = [
        "s3:GetBucketPublicAccessBlock",
        "s3:PutBucketPublicAccessBlock"
      ]
      Resource = [
        for bucket in aws_s3_bucket.environment :
        bucket.arn
      ]
    }]
  })
}

resource "aws_iam_role_policy_attachment" "logging" {
  role       = aws_iam_role.remediation.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_cloudwatch_log_group" "remediation" {
  name              = "/aws/lambda/security-guardrails-remediation"
  retention_in_days = 7
}

resource "aws_lambda_function" "remediation" {
  function_name    = "security-guardrails-remediation"
  role             = aws_iam_role.remediation.arn
  handler          = "remediation.lambda_handler"
  runtime          = "python3.12"
  filename         = "../lambda/remediation.zip"
  source_code_hash = filebase64sha256("../lambda/remediation.zip")
  timeout          = 30
  memory_size      = 128

  environment {
    variables = {
      ALLOWED_BUCKETS = join(",", [
        for bucket in aws_s3_bucket.environment :
        bucket.id
      ])
    }
  }

  depends_on = [
    aws_iam_role_policy.remediation,
    aws_iam_role_policy_attachment.logging,
    aws_cloudwatch_log_group.remediation
  ]
}

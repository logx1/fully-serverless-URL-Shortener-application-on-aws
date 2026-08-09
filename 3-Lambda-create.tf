# ==========================================
# LAMBDA FUNCTION 1: Create Short URL
# ==========================================

# 1. Package the first Python script
data "archive_file" "lambda_create_zip" {
  type        = "zip"
  source_file = "lambda_function_CreateShortUrl.py" # Local file for function 1
  output_path = "lambda_payload1.zip"
}

# 2. Deploy Function 1
resource "aws_lambda_function" "create_short_url" {
  function_name = "CreateShortUrl"
  runtime       = "python3.12"
  role          = aws_iam_role.lambda_role.arn

  filename         = data.archive_file.lambda_create_zip.output_path
  source_code_hash = data.archive_file.lambda_create_zip.output_base64sha256

  # Matches lambda_function_CreateShortUrl.py -> def lambda_handler(...)
  handler = "lambda_function_CreateShortUrl.lambda_handler"

  environment {
    variables = {
      TABLE_NAME = aws_dynamodb_table.url_shortener.name
    }
  }

  depends_on = [
    aws_iam_role_policy_attachment.dynamodb_access,
    aws_iam_role_policy_attachment.lambda_basic_execution
  ]
}

# ==========================================
# LAMBDA FUNCTION 2: Redirect / Get URL
# ==========================================

# 1. Package the second Python script
data "archive_file" "lambda_redirect_zip" {
  type        = "zip"
  source_file = "lambda_function_RedirectShortUrl.py" # Local file for function 2
  output_path = "lambda_payload2.zip"
}

# 2. Deploy Function 2
resource "aws_lambda_function" "redirect_url" {
  function_name = "RedirectShortUrl"
  runtime       = "python3.12"
  role          = aws_iam_role.lambda_role.arn # Reuses the SAME IAM role

  filename         = data.archive_file.lambda_redirect_zip.output_path
  source_code_hash = data.archive_file.lambda_redirect_zip.output_base64sha256

  # Matches lambda_function_RedirectShortUrl.py -> def lambda_handler(...)
  handler = "lambda_function_RedirectShortUrl.lambda_handler"

  environment {
    variables = {
      TABLE_NAME = aws_dynamodb_table.url_shortener.name
    }
  }

  depends_on = [
    aws_iam_role_policy_attachment.dynamodb_access,
    aws_iam_role_policy_attachment.lambda_basic_execution
  ]
}
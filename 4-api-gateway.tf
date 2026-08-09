# ==========================================
# 1. CREATE REST API
# ==========================================
resource "aws_api_gateway_rest_api" "url_shortener_api" {
  name        = "UrlShortenerAPI"
  description = "REST API for URL Shortener service"
}

# ==========================================
# 2. ROUTE 1: /create (POST)
# ==========================================
resource "aws_api_gateway_resource" "create_resource" {
  rest_api_id = aws_api_gateway_rest_api.url_shortener_api.id
  parent_id   = aws_api_gateway_rest_api.url_shortener_api.root_resource_id
  path_part   = "create"
}

resource "aws_api_gateway_method" "create_post" {
  rest_api_id      = aws_api_gateway_rest_api.url_shortener_api.id
  resource_id      = aws_api_gateway_resource.create_resource.id
  http_method      = "POST"
  authorization    = "NONE"
  api_key_required = true # 
}

resource "aws_api_gateway_integration" "create_lambda_integration" {
  rest_api_id             = aws_api_gateway_rest_api.url_shortener_api.id
  resource_id             = aws_api_gateway_resource.create_resource.id
  http_method             = aws_api_gateway_method.create_post.http_method
  integration_http_method = "POST"
  type                    = "AWS_PROXY"
  uri                     = aws_lambda_function.create_short_url.invoke_arn
}

# ==========================================
# 3. ROUTE 2: /{id} (GET)
# ==========================================
resource "aws_api_gateway_resource" "id_resource" {
  rest_api_id = aws_api_gateway_rest_api.url_shortener_api.id
  parent_id   = aws_api_gateway_rest_api.url_shortener_api.root_resource_id
  path_part   = "{id}"
}

resource "aws_api_gateway_method" "id_get" {
  rest_api_id      = aws_api_gateway_rest_api.url_shortener_api.id
  resource_id      = aws_api_gateway_resource.id_resource.id
  http_method      = "GET"
  authorization    = "NONE"
  api_key_required = false
}

resource "aws_api_gateway_integration" "redirect_lambda_integration" {
  rest_api_id             = aws_api_gateway_rest_api.url_shortener_api.id
  resource_id             = aws_api_gateway_resource.id_resource.id
  http_method             = aws_api_gateway_method.id_get.http_method
  integration_http_method = "POST"
  type                    = "AWS_PROXY"
  uri                     = aws_lambda_function.redirect_url.invoke_arn
}

# ==========================================
# 4. LAMBDA PERMISSIONS (Allow API Gateway to invoke Lambda)
# ==========================================
resource "aws_lambda_permission" "api_gateway_create" {
  statement_id  = "AllowExecutionFromAPIGateway"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.create_short_url.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_api_gateway_rest_api.url_shortener_api.execution_arn}/*/*"
}

resource "aws_lambda_permission" "api_gateway_redirect" {
  statement_id  = "AllowExecutionFromAPIGateway"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.redirect_url.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_api_gateway_rest_api.url_shortener_api.execution_arn}/*/*"
}

# ==========================================
# 5. DEPLOY API TO PROD STAGE
# ==========================================
resource "aws_api_gateway_deployment" "api_deployment" {
  rest_api_id = aws_api_gateway_rest_api.url_shortener_api.id

  # Triggers a redeployment when method/integration code changes
  triggers = {
    redeployment = sha1(jsonencode([
      aws_api_gateway_resource.create_resource.id,
      aws_api_gateway_method.create_post.id,
      aws_api_gateway_integration.create_lambda_integration.id,
      aws_api_gateway_resource.id_resource.id,
      aws_api_gateway_method.id_get.id,
      aws_api_gateway_integration.redirect_lambda_integration.id,
    ]))
  }

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_api_gateway_stage" "prod_stage" {
  deployment_id = aws_api_gateway_deployment.api_deployment.id
  rest_api_id   = aws_api_gateway_rest_api.url_shortener_api.id
  stage_name    = "prod"
}

# ==========================================
# 6. USAGE PLAN & API KEY
# ==========================================
resource "aws_api_gateway_usage_plan" "safe_plan" {
  name = "SafePlan"

  throttle_settings {
    rate_limit  = 50
    burst_limit = 100
  }

  quota_settings {
    limit  = 5000
    period = "DAY"
  }
}

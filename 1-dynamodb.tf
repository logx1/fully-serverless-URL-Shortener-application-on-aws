resource "aws_dynamodb_table" "url_shortener" {
  name         = "UrlShortenerTable"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "short_id"

  attribute {
    name = "short_id"
    type = "S"
  }
}
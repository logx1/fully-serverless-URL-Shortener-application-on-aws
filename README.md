# Fully Serverless URL Shortener Application on AWS

A fully serverless URL shortener infrastructure built on AWS using Terraform. This project provisions API Gateway, AWS Lambda functions running Python 3.12, and an Amazon DynamoDB table for fast, key-value URL mapping storage.

---

## Architecture Overview

1. **Amazon API Gateway (`REST API`)**: Exposes public/protected endpoints to manage short URL creation and redirection.
   - **`POST /create`**: Requires an API Key. Receives a target URL (and optional custom ID) and returns the generated short ID.
   - **`GET /{id}`**: Public endpoint. Retrieves the original URL associated with `id` and issues a `301 Moved Permanently` redirect.
2. **AWS Lambda**:
   - **`CreateShortUrl`** (`lambda_function_CreateShortUrl.py`): Generates a random 6-character short code or saves a custom code into DynamoDB.
   - **`RedirectShortUrl`** (`lambda_function_RedirectShortUrl.py`): Fetches the original URL from DynamoDB and returns a redirect response.
3. **Amazon DynamoDB**:
   - **`UrlShortenerTable`**: Primary key `short_id` (`String`). Uses `PAY_PER_REQUEST` (on-demand) billing mode.

---

## File Structure

```text
.
├── 0-provider.tf                        # Terraform provider & required version configuration
├── 1-dynamodb.tf                        # DynamoDB table resource definition
├── 2-iamrole.tf                         # IAM Role and policies for AWS Lambda execution
├── 3-Lambda-create.tf                   # Lambda function definitions and packaging settings
├── 4-api-gateway.tf                     # API Gateway resources, methods, integrations, and stages
├── lambda_function_CreateShortUrl.py    # Python Lambda handler for creating short URLs
├── lambda_function_RedirectShortUrl.py  # Python Lambda handler for redirecting short URLs
└── README.md                            # Project documentation
```

---

## API Reference & Usage

### 1. Create a Short URL

- **Endpoint**: `POST /create`
- **Headers**:
  - `Content-Type: application/json`
  - `x-api-key: <YOUR_API_KEY>` (Required)
- **Request Body**:
  ```json
  {
    "url": "https://www.example.com/very/long/url/path",
    "custom_id": "my-custom-alias"
  }
  ```
  *(Note: `custom_id` is optional. If omitted, a random 6-character alphanumeric string will be generated).*
- **Response** (`200 OK`):
  ```json
  {
    "message": "URL Created",
    "short_id": "my-custom-alias",
    "original_url": "https://www.example.com/very/long/url/path"
  }
  ```

### 2. Redirect to Original URL

- **Endpoint**: `GET /{id}`
- **Response**: `301 Moved Permanently` redirect to the target `long_url` stored in DynamoDB. Returns `404 Not Found` if the ID does not exist.

---

## Deployment Instructions

### Prerequisites

- [Terraform](https://www.terraform.io/downloads) >= 1.0
- [AWS CLI](https://aws.amazon.com/cli/) configured with proper access credentials
- Python 3.12 (for local development or testing)

### Steps

1. **Initialize Terraform**:
   ```bash
   terraform init
   ```

2. **Review Deployment Plan**:
   ```bash
   terraform plan
   ```

3. **Deploy Resources to AWS**:
   ```bash
   terraform apply
   ```

4. **Destroy Infrastructure** (when no longer needed):
   ```bash
   terraform destroy
   ```


               +-------------------------------------------------+
               |                   API Gateway                   |
               +-----------------------+-------------------------+
                                       |
                   +-------------------+-------------------+
                   |                                       |
             POST /create                              GET /{id}
            (API Key Required)                      (Public Access)
                   |                                       |
                   v                                       v
         +-------------------+                   +-------------------+
         |   Create Lambda   |                   |  Redirect Lambda  |
         +---------+---------+                   +---------+---------+
                   |                                       |
                   +-------------------+-------------------+
                                       |
                                       v
                             +-------------------+
                             |     DynamoDB      |
                             | (UrlShortenerTable)|
                             +-------------------+



# Fully Serverless URL Shortener Application on AWS

This project provides a **highly scalable, fully serverless URL Shortener** built with AWS managed services and AWS best practices.

## Architecture

- **Amazon API Gateway**: Exposes HTTPS endpoints for shorten and redirect operations.
- **AWS Lambda**: Handles business logic for URL creation, lookup, validation, and redirect responses.
- **Amazon DynamoDB**: Stores short-code mappings with low-latency access and automatic scaling.
- **Amazon Route 53** (optional): Custom domain routing for branded short links.
- **AWS CloudWatch**: Centralized logging, metrics, and alarms for observability.

## Core API Flow

1. **Create short URL**
   - Client sends a long URL to API Gateway.
   - Lambda validates input, generates a unique short code, and writes mapping to DynamoDB.
   - API returns a short URL.

2. **Resolve short URL**
   - Client requests the short code path.
   - API Gateway invokes Lambda.
   - Lambda reads the long URL from DynamoDB and returns an HTTP redirect response.

## AWS Best Practices Applied

- **Serverless-first design**: No EC2 or server management.
- **Horizontal scalability**: API Gateway, Lambda, and DynamoDB scale automatically.
- **Reliability**: Multi-AZ managed services and built-in fault tolerance.
- **Security**:
  - IAM least-privilege permissions for Lambda execution roles.
  - HTTPS endpoints via API Gateway.
  - Input validation to reduce malformed/abusive requests.
- **Cost efficiency**: Pay-per-request pricing across core services.
- **Operational excellence**:
  - CloudWatch metrics/alarms for errors, latency, and throttling.
  - Structured logs for tracing and debugging.

## Extensible Enhancements

- Add URL expiration with DynamoDB TTL.
- Add analytics (click counts, geolocation, referrer data).
- Add custom aliases for user-defined short codes.
- Add AWS WAF and usage plans for abuse protection.


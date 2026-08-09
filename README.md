readme_content = """# 🚀 Highly Scalable Serverless URL Shortener

A lightweight, cost-effective, and fully serverless URL Shortener service built on AWS using **Terraform (IaC)**, **Python**, **API Gateway**, **AWS Lambda**, and **DynamoDB**.

---

## 🛠️ Architecture Overview

The system is completely serverless—meaning zero infrastructure management, automatic scaling, and a pay-per-use cost model.

Code output
File saved successfully as README.md

```text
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
Key Components
AWS API Gateway (REST API): Front-door controller managing authentication, rate limiting, and request routing.

POST /create – Requires an API Key. Triggers the URL creation function.

GET /{id} – Public endpoint. Handles URL lookups and browser redirection.

AWS Lambda (Python 3.12): Executed purely on-demand to run core business logic.

CreateShortUrl – Generates short code mappings and stores them in DynamoDB.

RedirectShortUrl – Retrieves target URLs and responds with a 301 Redirect.

AWS DynamoDB: On-Demand NoSQL table storing mapping data (short_id ➔ long_url) with single-digit millisecond latency.

IAM & Security: Enforces least-privilege security permissions using execution roles.

API Usage Plan & Throttling: Protects backend resources against abuse (Rate limit: 50 req/sec, Burst limit: 100).

⚙️ Prerequisites
Before deploying, ensure you have:

AWS CLI configured with proper credentials (aws configure).

Terraform >= 1.0 installed.

Python 3.12+ installed locally.

📁 Repository Structure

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



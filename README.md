# Cloud Resume Challenge

My resume as a serverless website on AWS, with a visitor counter, infrastructure as code, and automated deploys.

**Live site:** https://dupskla71p1zg.cloudfront.net

## Architecture

```mermaid
flowchart LR
    Browser --> CloudFront
    CloudFront --> S3[S3 bucket, private]
    Browser -->|GET /count| API[API Gateway]
    API --> Lambda[Lambda, Python]
    Lambda --> DynamoDB
```

- **Frontend:** static HTML, CSS and JavaScript in a private S3 bucket, served through CloudFront over HTTPS. Only CloudFront can read the bucket (Origin Access Control).
- **Visitor counter:** the page calls an HTTP API in API Gateway. A Python Lambda function adds 1 to an item in DynamoDB with an atomic update and returns the total.
- **Permissions:** the Lambda runs with an IAM role that can only update that one table and write its logs. API Gateway and CloudFront are allowed in through resource policies scoped to this API and this distribution.

## Infrastructure as code

Every AWS resource is defined in Terraform (`infra/`). The resources were first built by hand to learn each service, then imported into Terraform until `terraform plan` reported no changes. The Terraform state lives in a versioned S3 bucket with state locking.

## CI/CD

GitHub Actions (`.github/workflows/deploy.yml`):

1. **test:** runs the Lambda unit tests with pytest, using moto to simulate DynamoDB.
2. **deploy:** if the tests pass on `main`, assumes an AWS role through OIDC, syncs the site to S3 and invalidates the CloudFront cache.

No AWS access keys are stored in GitHub. The deploy role trusts only this repository's `main` branch and can only write to the site bucket and invalidate this distribution.

## Run the tests locally

```bash
cd backend
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements-dev.txt
pytest -v
```

## Repository layout

```
backend/    Lambda function and tests
frontend/   Website files
infra/      Terraform configuration
.github/    GitHub Actions workflow
```

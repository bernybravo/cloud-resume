# Cloud Resume Challenge

My resume as a serverless website on AWS, with a visitor counter, infrastructure as code, and automated deploys.

**Live site:** https://bernybravo.com

## Architecture

```mermaid
flowchart LR
    Browser -->|bernybravo.com| CloudFront
    CloudFront --> S3[S3 bucket, private]
    Browser -->|GET /count| API[API Gateway]
    API --> Lambda[Lambda, Python]
    Lambda --> DynamoDB
```

- **Domain:** bernybravo.com is registered in Route 53, with an ACM certificate on CloudFront. A CloudFront Function redirects www.bernybravo.com to the apex domain.
- **Frontend:** static HTML, CSS and JavaScript in a private S3 bucket, served through CloudFront over HTTPS. Only CloudFront can read the bucket (Origin Access Control).
- **Visitor counter:** the page calls an HTTP API in API Gateway. A Python Lambda function adds 1 to an item in DynamoDB with an atomic update and returns the total.
- **Permissions:** the Lambda runs with an IAM role that can only update that one table and write its logs. API Gateway and CloudFront are allowed in through resource policies scoped to this API and this distribution.

## Infrastructure as code

Every AWS resource is defined in Terraform (`infra/`). The resources were first built by hand to learn each service, then imported into Terraform until `terraform plan` reported no changes. The Terraform state lives in a versioned S3 bucket with state locking.

## CI/CD

GitHub Actions (`.github/workflows/deploy.yml`). Changes reach `main` only through pull requests, and branch protection requires the checks to pass.

On every pull request:

1. **test:** runs the Lambda unit tests with pytest, using moto to simulate DynamoDB.
2. **terraform-plan:** checks formatting, validates the code and shows the plan, using a read-only role.

On merge to `main`:

1. **test:** runs the tests again.
2. **terraform-apply:** applies the infrastructure changes.
3. **deploy:** syncs the site to S3 and invalidates the CloudFront cache.

No AWS access keys are stored in GitHub. Each job assumes its own IAM role through OIDC:

| Role | Who can assume it | What it can do |
| --- | --- | --- |
| plan | Pull requests in this repository | Read only |
| apply | This repository's `main` branch | Manage the infrastructure; IAM is limited to this project's roles, and the role cannot change its own permissions |
| deploy | This repository's `main` branch | Write to the site bucket and invalidate this distribution |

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


# Cloud Resume Challenge

My resume as a serverless website on AWS, with a visitor counter, infrastructure as code, automated deploys, and monitoring that has been tested by breaking things on purpose.

**Live site:** https://bernybravo.com

## Architecture

```mermaid
flowchart LR
    Browser -->|bernybravo.com| CloudFront
    CloudFront --> S3[S3 bucket, private]
    Browser -->|api.bernybravo.com/count| API[API Gateway]
    API --> Lambda[Lambda, Python]
    Lambda --> DynamoDB
    Lambda -. logs and metrics .-> CloudWatch
    API -. metrics .-> CloudWatch
    CloudWatch -->|alarm| SNS
    SNS --> Email
```

- **Domain:** bernybravo.com is registered in Route 53, with ACM certificates for the site (on CloudFront) and for the API (a regional custom domain in API Gateway). A CloudFront Function redirects www.bernybravo.com to the apex domain.
- **Frontend:** static HTML, CSS and JavaScript in a private S3 bucket, served through CloudFront over HTTPS. Only CloudFront can read the bucket (Origin Access Control).
- **Visitor counter:** the page calls an HTTP API at api.bernybravo.com. A Python Lambda function adds 1 to an item in DynamoDB with an atomic update and returns the total. If the API fails, the site still loads and the counter stays hidden.
- **Permissions:** the Lambda runs with an IAM role that can only update that one table and write its logs. API Gateway and CloudFront are allowed in through resource policies scoped to this API and this distribution.

## Infrastructure as code

Every AWS resource is defined in Terraform (`infra/`). The resources were first built by hand to learn each service, then imported into Terraform until `terraform plan` reported no changes. The Terraform state lives in S3 with state locking, and the hosted zone and the table are protected with `prevent_destroy`.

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

## Monitoring and alerts

Defined in `infra/monitoring.tf`:

- **Two CloudWatch alarms:** errors in the Lambda, and 5xx responses from the API. Each fires on 1 or more in a 5 minute window and emails me through SNS, both when it fires and when it recovers.
- **Log retention:** the Lambda's logs are kept for 14 days.
- **Throttling:** the API accepts 10 requests per second, with bursts of 20.

## Tested by breaking it

- **Game day:** I destroyed the API and the Lambda with `terraform destroy -target` and rebuilt them with `terraform apply`. The site stayed up with the counter hidden, the outage lasted 1 minute 26 seconds, and no data was lost. Planning it showed a hidden dependency: destroying the Lambda's role would also have removed part of the CI pipeline's IAM policy, so the drill was scoped to avoid it.
- **Simulated incident:** I changed the Lambda's configuration by hand, outside Terraform, to point at a table that does not exist. The alarm emailed me within a minute, the logs showed the cause, `terraform plan` found the drift, and `terraform apply` restored it. The error said AccessDenied, but the real cause was configuration, not permissions.

What to do when an alarm fires is written down in the [runbook](docs/runbook.md).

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
docs/       Runbook
frontend/   Website files
infra/      Terraform configuration
.github/    GitHub Actions workflow
```

# Runbook: Cloud Resume

Alerts arrive by email through the SNS topic `cloud-resume-alerts`. All times are in UTC.

## Alerts

### cloud-resume-lambda-errors

**What it watches:** the `Errors` metric of `AWS/Lambda` for `cloud-resume-counter`. It fires on 1 or more errors in a 5 minute window. Missing data counts as OK.

**What it means:** the counter Lambda ran and failed. Any exception fires it.

**What visitors see:** the resume loads normally, but the visit counter disappears from the footer. The browser gets a 500 from the API.

Example from the Lambda log:

```
[ERROR] ClientError: An error occurred (AccessDeniedException) when calling the UpdateItem operation:
... is not authorized to perform: dynamodb:UpdateItem on resource:
arn:aws:dynamodb:us-east-2:294556735274:table/tabla-que-no-existe
```

### cloud-resume-api-5xx

**What it watches:** the `5xx` metric of `AWS/ApiGateway` for the counter API. It fires on 1 or more server errors in a 5 minute window.

**What it means:** API Gateway answered a visitor with a server error (500 to 599).

**What visitors see:** the same as above.

**It can fire alone.** If API Gateway cannot invoke the Lambda (for example, the `aws_lambda_permission` is missing), the API returns 500 but the Lambda never runs, so `cloud-resume-lambda-errors` stays quiet.

**It does not fire on 4xx errors,** like 403 or the 429 from throttling.

Example email:

```
ALARM: "cloud-resume-api-5xx" in US East (Ohio)
Threshold Crossed: 1 datapoint [3.0 (26/12/26 20:47:00)] was greater than or equal to the threshold (1.0).
```

### Blind spot

If the API itself is gone, there are no metrics and neither alarm fires. The domain answers 403.

## First checks

Check in this order: email, logs, GitHub Actions, drift.

1. **Email:** which alarm fired, and when (UTC)?

2. **Logs:**

   ```bash
   aws logs tail /aws/lambda/cloud-resume-counter --since 15m --format short | grep -iE "error|exception" | head -5
   ```

   Read the resource ARN in the error. If it points to the wrong table or resource, the problem is configuration, not permissions.

3. **GitHub Actions:** was there a merge to `main` shortly before the alarm? If so, it is the first suspect.

4. **Drift:**

   ```bash
   cd infra
   terraform plan
   ```

   `No changes` means AWS matches `main`, so nobody changed anything by hand. Any change in the plan is drift: something was changed outside Terraform.

If the plan shows changes, restore the working version first with `terraform apply` from `main`, and investigate the change after the service is back. Do not try to fix the manual change in place.

## Known causes and fixes

| Symptom | Cause | Fix |
|---|---|---|
| 500 from the API, both alarms fire, AccessDeniedException on the wrong table in the logs | `TABLE_NAME` changed by hand in the Lambda | `terraform plan` shows the drift, `terraform apply` from `main` restores it |
| 403 from `api.bernybravo.com`, no alarms, no new logs | The API or the Lambda was deleted, so the API mapping is gone | `terraform apply` from `main` recreates them |

## Verify recovery

1. `curl -s https://api.bernybravo.com/count` returns the count.
2. `terraform plan` shows `No changes`.
3. An OK email arrives for every alarm that fired.

## Notes

- **AccessDenied does not always mean missing permissions.** IAM checks permissions before DynamoDB checks whether the table exists, so a wrong table name also shows up as AccessDenied. Do not widen the IAM policy. Read the ARN.
- **Use UTC for the timeline** (`date -u +%T`). The NAS, the phone and AWS can each show a different time zone.
- **Applying from the NAS is break glass:** only when production is broken and the pipeline cannot help. Afterwards, AWS must still match `main`.
- **Silence is not always health.** If the API is gone, there are no metrics to alarm on.

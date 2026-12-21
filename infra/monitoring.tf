locals {
  alert_email = "tucorreo@ejemplo.com"
}

import {
  to = aws_cloudwatch_log_group.counter
  id = "/aws/lambda/cloud-resume-counter"
}

# Literal name, not a reference: monitoring must outlive what it monitors.
resource "aws_cloudwatch_log_group" "counter" {
  name              = "/aws/lambda/cloud-resume-counter"
  retention_in_days = 14
  tags              = { Project = "cloud-resume" }
}

resource "aws_sns_topic" "alerts" {
  name = "cloud-resume-alerts"
  tags = { Project = "cloud-resume" }
}

resource "aws_sns_topic_subscription" "email" {
  topic_arn = aws_sns_topic.alerts.arn
  protocol  = "email"
  endpoint  = local.alert_email
}

resource "aws_cloudwatch_metric_alarm" "lambda_errors" {
  alarm_name          = "cloud-resume-lambda-errors"
  alarm_description   = "The counter Lambda returned errors"
  namespace           = "AWS/Lambda"
  metric_name         = "Errors"
  dimensions          = { FunctionName = "cloud-resume-counter" }
  statistic           = "Sum"
  period              = 300
  evaluation_periods  = 1
  threshold           = 1
  comparison_operator = "GreaterThanOrEqualToThreshold"
  treat_missing_data  = "notBreaching"
  alarm_actions       = [aws_sns_topic.alerts.arn]
  ok_actions          = [aws_sns_topic.alerts.arn]
  tags                = { Project = "cloud-resume" }
}

resource "aws_cloudwatch_metric_alarm" "api_5xx" {
  alarm_name          = "cloud-resume-api-5xx"
  alarm_description   = "The counter API returned 5xx errors"
  namespace           = "AWS/ApiGateway"
  metric_name         = "5xx"
  dimensions          = { ApiId = aws_apigatewayv2_api.counter.id }
  statistic           = "Sum"
  period              = 300
  evaluation_periods  = 1
  threshold           = 1
  comparison_operator = "GreaterThanOrEqualToThreshold"
  treat_missing_data  = "notBreaching"
  alarm_actions       = [aws_sns_topic.alerts.arn]
  ok_actions          = [aws_sns_topic.alerts.arn]
  tags                = { Project = "cloud-resume" }
}

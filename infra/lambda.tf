data "archive_file" "counter" {
  type             = "zip"
  source_file      = "${path.module}/../backend/counter.py"
  output_path      = "${path.module}/build/counter.zip"
  output_file_mode = "0644"
}

resource "aws_lambda_function" "counter" {
  function_name = "cloud-resume-counter"
  role          = aws_iam_role.counter.arn
  handler       = "counter.lambda_handler"
  runtime       = "python3.13"
  architectures = ["arm64"]
  memory_size   = 128
  timeout       = 3

  filename         = data.archive_file.counter.output_path
  source_code_hash = data.archive_file.counter.output_base64sha256

  environment {
    variables = {
      TABLE_NAME = aws_dynamodb_table.visits.name
    }
  }
}

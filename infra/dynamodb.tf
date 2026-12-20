resource "aws_dynamodb_table" "visits" {
  name         = "cloud-resume-visits"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "id"

  attribute {
    name = "id"
    type = "S"
  }

  tags = {
    Project = "cloud-resume"
  }

  lifecycle {
    prevent_destroy = true
  }
}

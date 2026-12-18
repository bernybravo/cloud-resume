import {
  to = aws_s3_bucket.site
  id = "berny-cloud-resume-bravo"
}

import {
  to = aws_s3_bucket_public_access_block.site
  id = "berny-cloud-resume-bravo"
}

resource "aws_s3_bucket" "site" {
  bucket = "berny-cloud-resume-bravo"
}

resource "aws_s3_bucket_public_access_block" "site" {
  bucket = aws_s3_bucket.site.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

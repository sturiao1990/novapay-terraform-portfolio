# Public-access block of the receipts bucket. Only this block is managed by Terraform:
# the bucket novapay-receipts-601699042613 itself stays in the CloudFormation stack "novapay"
# (managed-by=platform) and must never be imported or modified here.

import {
  to = aws_s3_bucket_public_access_block.receipts
  id = "novapay-receipts-XYZ"
}

resource "aws_s3_bucket_public_access_block" "receipts" {
  bucket = "novapay-receipts-XYZ"

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

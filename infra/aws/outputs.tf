output "aws_account_id" {
  value = var.aws_account_id
}

output "s3_bucket_blue" {
  value = aws_s3_bucket.blue.bucket
}

output "s3_bucket_green" {
  value = aws_s3_bucket.green.bucket
}

output "cloudfront_distribution_id" {
  value = aws_cloudfront_distribution.hub.id
}

output "cloudfront_domain" {
  value = aws_cloudfront_distribution.hub.domain_name
}

output "cdn_domain" {
  value = var.domain_name
}

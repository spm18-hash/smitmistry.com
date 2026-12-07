# Copy these into GitHub: Settings > Secrets and variables > Actions > Variables
output "AWS_ROLE_ARN" {
  value = aws_iam_role.deploy.arn
}

output "AWS_REGION" {
  value = var.aws_region
}

output "S3_BUCKET" {
  value = aws_s3_bucket.site.bucket
}

output "CLOUDFRONT_DISTRIBUTION_ID" {
  value = aws_cloudfront_distribution.site.id
}

output "cloudfront_domain_name" {
  value = aws_cloudfront_distribution.site.domain_name
}

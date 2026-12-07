variable "aws_region" {
  type    = string
  default = "ap-south-1"
}

variable "bucket_name" {
  type    = string
  default = "smitmistry.com-867633231794-ap-south-1-an"
}

variable "github_repos" {
  description = <<-EOT
      Repository identifiers exactly as they appear in the GitHub OIDC "sub" claim.
      GitHub may issue either owner/name or the ID form owner@ID/name@ID, so list both
      if unsure. Only your own repository can match either.
    EOT
  type        = list(string)
}


variable "github_environment" {
  description = "GitHub environment the deploy job runs in"
  type        = string
  default     = "production"
}

variable "domain_names" {
  description = "Domain names (aliases) served by CloudFront"
  type        = list(string)
}

variable "acm_certificate_arn" {
  description = "ACM certificate ARN. Must be in us-east-1 for CloudFront"
  type        = string
}


variable "price_class" {
  type    = string
  default = "PriceClass_All"
}

variable "hosted_zone_name" {
  description = "Route 53 hosted zone that holds the site's DNS records"
  type        = string
  default     = "smitmistry.com"
}

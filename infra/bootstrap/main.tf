# Run ONCE by hand with admin credentials (local state is fine for this folder):
#   cd infra/bootstrap
#   terraform init
#   terraform apply -var='github_repos=["OWNER/REPO","OWNER@ID/REPO@ID"]'
#
# Creates the GitHub OIDC provider, the Terraform state bucket and the two roles
# used by infra.yml. The main config in infra/ looks the OIDC provider up, so this
# must be applied first.

terraform {
  required_version = ">= 1.10"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  backend "s3" {
    bucket       = "smitmistry-com-867633231794-ap-south-1-tfstate"
    key          = "bootstrap/terraform.tfstate"
    region       = "ap-south-1"
    encrypt      = true
    use_lockfile = true
  }
}


provider "aws" {
  region = "ap-south-1"

  default_tags {
    tags = {
      Project   = "smitmistry.com"
      ManagedBy = "terraform-bootstrap"
    }
  }
}

variable "github_repos" {
  description = "Repo identifiers as they appear in the OIDC sub claim (owner/name and/or owner@ID/name@ID)"
  type        = list(string)
}

variable "state_bucket_name" {
  type    = string
  default = "smitmistry-com-867633231794-ap-south-1-tfstate"
}

variable "apply_environment" {
  description = "GitHub environment allowed to run terraform apply"
  type        = string
  default     = "infra"
}

# ---------- State bucket ----------

resource "aws_s3_bucket" "state" {
  bucket = var.state_bucket_name
}

resource "aws_s3_bucket_versioning" "state" {
  bucket = aws_s3_bucket.state.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_public_access_block" "state" {
  bucket                  = aws_s3_bucket.state.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# ---------- GitHub OIDC ----------

resource "aws_iam_openid_connect_provider" "github" {
  url            = "https://token.actions.githubusercontent.com"
  client_id_list = ["sts.amazonaws.com"]
}

locals {
  oidc_arn = aws_iam_openid_connect_provider.github.arn
}

data "aws_iam_policy_document" "trust_plan" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [local.oidc_arn]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    # Pull request runs only
    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:sub"
      values   = [for r in var.github_repos : "repo:${r}:pull_request"]
    }
  }
}

data "aws_iam_policy_document" "trust_apply" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [local.oidc_arn]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    # Only jobs in the protected "infra" environment
    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:sub"
      values   = [for r in var.github_repos : "repo:${r}:environment:${var.apply_environment}"]
    }
  }
}

# ---------- Plan role (pull requests): read-only + state access ----------

resource "aws_iam_role" "plan" {
  name               = "GitHubActions-smitmistry-com-terraform-plan"
  assume_role_policy = data.aws_iam_policy_document.trust_plan.json
}

resource "aws_iam_role_policy_attachment" "plan_readonly" {
  role       = aws_iam_role.plan.name
  policy_arn = "arn:aws:iam::aws:policy/ReadOnlyAccess"
}

data "aws_iam_policy_document" "state_access" {
  statement {
    actions   = ["s3:ListBucket"]
    resources = [aws_s3_bucket.state.arn]
  }

  statement {
    # Includes the .tflock lock file used by use_lockfile
    actions   = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"]
    resources = ["${aws_s3_bucket.state.arn}/*"]
  }
}

resource "aws_iam_role_policy" "plan_state" {
  name   = "state-access"
  role   = aws_iam_role.plan.id
  policy = data.aws_iam_policy_document.state_access.json
}

# ---------- Apply role (main branch, protected environment) ----------
# AdministratorAccess is the simple option. Tighten it later to the services
# you actually manage (S3, CloudFront, IAM roles/policies).

resource "aws_iam_role" "apply" {
  name               = "GitHubActions-smitmistry-com-terraform-apply"
  assume_role_policy = data.aws_iam_policy_document.trust_apply.json
}

resource "aws_iam_role_policy_attachment" "apply_admin" {
  role       = aws_iam_role.apply.name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}

output "state_bucket" {
  value = aws_s3_bucket.state.bucket
}

output "TF_PLAN_ROLE_ARN" {
  value = aws_iam_role.plan.arn
}

output "TF_APPLY_ROLE_ARN" {
  value = aws_iam_role.apply.arn
}

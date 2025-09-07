terraform {
  required_version = ">= 1.5.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = ">= 4.0"
    }
  }
}

provider "aws" {
  region  = "ap-southeast-1"
  profile = var.aws_profile
}

provider "aws" {
  alias   = "us-east-1"
  region  = "us-east-1"
  profile = var.aws_profile
}

# OIDC trust so Actions can assume role without static keys
resource "aws_iam_openid_connect_provider" "github" {
  url             = "https://token.actions.githubusercontent.com"
  client_id_list  = ["sts.amazonaws.com"]
  thumbprint_list = ["6938fd4d98bab03faadb97b34396831e3780aea1"]
}

resource "aws_iam_role" "edenos_actions" {
  name = "EdenOS-GitHub-Actions"
  assume_role_policy = <<POLICY
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": { "Federated": "${aws_iam_openid_connect_provider.github.arn}" },
      "Action": "sts:AssumeRoleWithWebIdentity",
      "Condition": {
        "StringLike": {
          "token.actions.githubusercontent.com:sub": "repo:${var.github_owner}/${var.github_repo}:*"
        }
      }
    }
  ]
}
POLICY
}

# S3 static hosting buckets (blue/green)
locals {
  bucket_blue  = "${var.project_name}-hub-${var.env}-blue"
  bucket_green = "${var.project_name}-hub-${var.env}-green"
}

resource "aws_s3_bucket" "blue"  { 
  bucket = local.bucket_blue  
  force_destroy = true 
}

resource "aws_s3_bucket" "green" { 
  bucket = local.bucket_green 
  force_destroy = true 
}

resource "aws_s3_bucket_website_configuration" "blue" {
  bucket = aws_s3_bucket.blue.id
  index_document { suffix = "index.html" }
  error_document { key    = "index.html" }
}

resource "aws_s3_bucket_website_configuration" "green" {
  bucket = aws_s3_bucket.green.id
  index_document { suffix = "index.html" }
  error_document { key    = "index.html" }
}

# Public read so CloudFront can fetch objects (website endpoints)
resource "aws_s3_bucket_policy" "blue" {
  bucket = aws_s3_bucket.blue.id
  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Effect    = "Allow",
      Principal = "*",
      Action    = ["s3:GetObject"],
      Resource  = "${aws_s3_bucket.blue.arn}/*"
    }]
  })
}

resource "aws_s3_bucket_policy" "green" {
  bucket = aws_s3_bucket.green.id
  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Effect    = "Allow",
      Principal = "*",
      Action    = ["s3:GetObject"],
      Resource  = "${aws_s3_bucket.green.arn}/*"
    }]
  })
}

# ACM cert in us-east-1 for CloudFront, DNS validated via Cloudflare
resource "aws_acm_certificate" "edenos" {
  provider          = aws.us-east-1
  domain_name       = var.domain_name
  validation_method = "DNS"
}

# Cloudflare provider uses env vars CLOUDFLARE_API_TOKEN at runtime if you apply via CI
provider "cloudflare" {}

resource "cloudflare_record" "acm_validation" {
  zone_id = var.cloudflare_zone_id
  name    = tolist(aws_acm_certificate.edenos.domain_validation_options)[0].resource_record_name
  type    = tolist(aws_acm_certificate.edenos.domain_validation_options)[0].resource_record_type
  value   = tolist(aws_acm_certificate.edenos.domain_validation_options)[0].resource_record_value
  ttl     = 60
}

resource "aws_acm_certificate_validation" "edenos" {
  provider                = aws.us-east-1
  certificate_arn         = aws_acm_certificate.edenos.arn
  validation_record_fqdns = [cloudflare_record.acm_validation.hostname]
}

# CloudFront with both origins; choose active by var.active_color
resource "aws_cloudfront_distribution" "hub" {
  enabled             = true
  is_ipv6_enabled     = true
  comment             = "EdenOS Hub Blue/Green"
  default_root_object = "index.html"

  origin {
    domain_name = aws_s3_bucket_website_configuration.blue.website_endpoint
    origin_id   = "blue-origin"
    custom_origin_config {
      http_port              = 80
      https_port             = 443
      origin_protocol_policy = "http-only"
      origin_ssl_protocols   = ["TLSv1.2"]
    }
  }

  origin {
    domain_name = aws_s3_bucket_website_configuration.green.website_endpoint
    origin_id   = "green-origin"
    custom_origin_config {
      http_port              = 80
      https_port             = 443
      origin_protocol_policy = "http-only"
      origin_ssl_protocols   = ["TLSv1.2"]
    }
  }

  default_cache_behavior {
    allowed_methods  = ["GET", "HEAD"]
    cached_methods   = ["GET", "HEAD"]
    target_origin_id = var.active_color == "blue" ? "blue-origin" : "green-origin"

    forwarded_values {
      query_string = false
      cookies { forward = "none" }
    }

    viewer_protocol_policy = "redirect-to-https"
    min_ttl  = 0
    default_ttl = 3600
    max_ttl     = 86400
  }

  restrictions { geo_restriction { restriction_type = "none" } }

  viewer_certificate {
    acm_certificate_arn      = aws_acm_certificate_validation.edenos.certificate_arn
    ssl_support_method       = "sni-only"
    minimum_protocol_version = "TLSv1.2_2021"
  }

  aliases = [var.domain_name]
}

# Cloudflare DNS to CloudFront
resource "cloudflare_record" "hub_cname" {
  zone_id = var.cloudflare_zone_id
  name    = var.domain_name
  type    = "CNAME"
  value   = aws_cloudfront_distribution.hub.domain_name
  proxied = true
}

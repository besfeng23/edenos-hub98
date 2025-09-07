variable "project_name" { 
  default = "edenos" 
}

variable "env" { 
  default = "prod" 
}

variable "domain_name" {
  description = "EdenOS Hub custom domain (e.g., hub.edenos.yourdomain.com)"
}

variable "aws_profile" {
  description = "AWS CLI profile to use"
  default     = "default"
}

variable "aws_account_id" {
  description = "AWS Account ID for outputs and role references"
}

variable "github_owner" {
  description = "GitHub org/user for OIDC trust"
}

variable "github_repo" {
  description = "GitHub repo for OIDC trust"
}

variable "cloudflare_zone_id" {
  description = "Cloudflare Zone ID used for DNS + ACM validation"
}

variable "active_color" {
  description = "Which color is live behind CloudFront: blue | green"
  type        = string
  default     = "blue"
  validation {
    condition     = contains(["blue","green"], var.active_color)
    error_message = "active_color must be 'blue' or 'green'."
  }
}

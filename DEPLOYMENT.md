# EdenOS Hub Deployment Guide

## 🚀 Complete "Everything Pack" Setup

This guide walks you through deploying the complete EdenOS Hub with Win98 UI, blue/green deployment, and full AWS infrastructure.

## Prerequisites

- GitHub repository (this code)
- AWS account with CLI configured
- Cloudflare account with API token
- Domain name for custom hosting

## Step 1: GitHub Pages (Immediate Deploy)

The fastest way to get EdenOS Hub live:

```bash
# Push to main branch - GitHub Pages deploys automatically
git add .
git commit -m "feat: EdenOS Hub Win98 scaffold"
git push origin main
```

Your site will be available at: `https://yourusername.github.io/edenos-hub98`

## Step 2: AWS Infrastructure Setup

### 2.1 Configure Terraform Variables

```bash
cd infra/aws
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your values:
```

```hcl
active_color = "blue"
project_name = "edenos"
env          = "prod"
domain_name  = "hub.edenos.yourdomain.com"  # Your custom domain
aws_profile  = "default"
aws_account_id = "123456789012"             # Your AWS account ID
github_owner = "your-github-username"       # Your GitHub username
github_repo  = "edenos-hub98"
cloudflare_zone_id = "your-cloudflare-zone-id"
```

### 2.2 Deploy Infrastructure

```bash
terraform init
terraform apply -auto-approve
```

This creates:
- S3 buckets (blue/green)
- CloudFront distribution
- ACM SSL certificate
- OIDC trust for GitHub Actions
- Cloudflare DNS records

## Step 3: GitHub Secrets Setup

Set these secrets in GitHub → Settings → Secrets and Variables → Actions:

- `AWS_ACCOUNT_ID`: Your AWS account ID
- `CDN_DOMAIN`: Your custom domain (e.g., hub.edenos.yourdomain.com)
- `CLOUDFLARE_ZONE_ID`: Your Cloudflare zone ID
- `CLOUDFLARE_API_TOKEN`: Your Cloudflare API token

### 3.1 Sync Terraform Outputs

Run the "Sync Terraform Outputs to GitHub Secrets" workflow to automatically populate:
- `AWS_S3_BUCKET_BLUE`
- `AWS_S3_BUCKET_GREEN`
- `AWS_CLOUDFRONT_DIST_ID`

## Step 4: Deploy to AWS

### 4.1 Deploy to Idle Color

1. Go to GitHub Actions → "Deploy to AWS S3 + CloudFront (Blue/Green)"
2. Click "Run workflow"
3. Set:
   - `color`: green (or blue if blue is currently idle)
   - `promote`: false
4. Click "Run workflow"

This deploys to the idle bucket without affecting live traffic.

### 4.2 Test Deployment

Verify the deployment works by checking the CloudFront distribution URL or testing with a custom Host header.

### 4.3 Promote to Live

1. Re-run the same workflow
2. Set:
   - `color`: green (same as step 4.1)
   - `promote`: true
3. Click "Run workflow"

This switches CloudFront to serve from the green bucket.

## Step 5: Custom Domain (Optional)

If you want to use your custom domain instead of CloudFront:

1. Update `public/CNAME` with your domain
2. Push to main branch
3. GitHub Pages will serve from your custom domain

## Blue/Green Deployment Workflow

### Normal Deployment
1. Deploy to idle color (blue or green)
2. Test the deployment
3. Promote to live
4. Previous color becomes idle for next deployment

### Rollback
1. Deploy to previous color
2. Promote immediately
3. Live traffic switches back instantly

### Emergency Rollback
```bash
# Quick Terraform rollback
cd infra/aws
# Edit terraform.tfvars to switch active_color
terraform apply -auto-approve
```

## Monitoring

### GitHub Pages
- Check Actions tab for deployment status
- View site at `https://yourusername.github.io/edenos-hub98`

### AWS CloudFront
- Monitor CloudFront metrics in AWS Console
- Check S3 bucket contents
- Verify SSL certificate status

### Custom Domain
- Check Cloudflare DNS records
- Verify SSL certificate validation

## Troubleshooting

### Build Failures
```bash
# Test build locally
npm run build
```

### Terraform Issues
```bash
# Check Terraform state
terraform plan
terraform show
```

### GitHub Actions Issues
- Check workflow logs in Actions tab
- Verify secrets are set correctly
- Ensure OIDC trust is configured

### CloudFront Issues
- Check S3 bucket policies
- Verify ACM certificate status
- Test CloudFront distribution directly

## Cost Optimization

- S3 storage: ~$0.023/GB/month
- CloudFront: ~$0.085/GB transfer
- ACM certificate: Free
- Route53: $0.50/hosted zone/month (if using Route53)

## Security

- OIDC trust eliminates need for static AWS keys
- S3 buckets are public-read only (required for static hosting)
- CloudFront provides DDoS protection
- ACM provides free SSL certificates

## Next Steps

- Add WAF rules for additional security
- Set up monitoring and alerting
- Implement CI/CD pipeline optimizations
- Add staging environment
- Configure custom error pages

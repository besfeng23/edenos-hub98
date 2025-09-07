# EdenOS Hub - Win98 Style

A complete "everything pack" for EdenOS Hub with Win98 aesthetics, blue/green deployment, and full AWS infrastructure.

## Features

- 🖥️ **Win98 UI**: Authentic Windows 98 interface using 98.css
- 🚀 **Dual Deployment**: GitHub Pages (fast) + AWS S3/CloudFront (production)
- 🔄 **Blue/Green**: Zero-downtime deployments with instant rollback
- 🔐 **OIDC Trust**: No static AWS keys, secure GitHub Actions integration
- 🌐 **Custom Domain**: Cloudflare DNS + ACM SSL certificate
- 📊 **Demo Data**: Seed data and mock APIs for immediate testing

## Quick Start

### 1. GitHub Pages (Immediate)
```bash
# Already configured - just push to main
git add .
git commit -m "feat: EdenOS Hub Win98 scaffold"
git push origin main
```

### 2. AWS Infrastructure (Production)
```bash
# Set up your terraform.tfvars
cp infra/aws/terraform.tfvars.example infra/aws/terraform.tfvars
# Edit terraform.tfvars with your values

# Deploy infrastructure
cd infra/aws
terraform init
terraform apply -auto-approve

# Sync outputs to GitHub secrets
# Go to Actions → "Sync Terraform Outputs to GitHub Secrets" → Run workflow
```

### 3. Deploy to AWS
```bash
# Deploy to green bucket (non-live)
# Go to Actions → "Deploy to AWS S3 + CloudFront (Blue/Green)"
# Set color: green, promote: false

# Test the deployment, then promote to live
# Re-run with color: green, promote: true
```

## Configuration

### Required GitHub Secrets
- `AWS_ACCOUNT_ID`: Your AWS account ID
- `CDN_DOMAIN`: Your custom domain (e.g., hub.edenos.yourdomain.com)
- `CLOUDFLARE_ZONE_ID`: Your Cloudflare zone ID
- `CLOUDFLARE_API_TOKEN`: Your Cloudflare API token

### Terraform Variables
See `infra/aws/terraform.tfvars.example` for all required variables.

## Architecture

```
┌─────────────────┐    ┌──────────────────┐    ┌─────────────────┐
│   GitHub Pages  │    │  Cloudflare DNS  │    │  AWS CloudFront │
│   (Fast Deploy) │    │  (Custom Domain) │    │  (Production)   │
└─────────────────┘    └──────────────────┘    └─────────────────┘
                                │                        │
                                └────────────────────────┼─────────────────┐
                                                         │                 │
                                                         ▼                 ▼
                                                ┌─────────────┐  ┌─────────────┐
                                                │ S3 Bucket   │  │ S3 Bucket   │
                                                │ (Blue)      │  │ (Green)     │
                                                └─────────────┘  └─────────────┘
```

## Blue/Green Deployment

1. **Deploy to idle color**: Deploy to green while blue is live
2. **Test**: Verify deployment works correctly
3. **Promote**: Switch CloudFront origin to green
4. **Rollback**: If issues, switch back to blue instantly

## Development

```bash
# Install dependencies
npm install

# Start dev server
npm run dev

# Build for production
npm run build
```

## File Structure

```
edenos-hub98/
├── src/
│   ├── App.jsx              # Win98 UI component
│   └── api/
│       └── mock.js          # Mock API functions
├── public/
│   └── seed.json            # Demo data
├── infra/aws/               # Terraform infrastructure
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   └── terraform.tfvars.example
└── .github/workflows/       # GitHub Actions
    ├── deploy.yml           # GitHub Pages
    ├── deploy-aws.yml       # AWS deployment
    └── sync-secrets.yml     # Terraform → GitHub secrets
```

## License

MIT
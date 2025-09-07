#!/bin/bash
# EdenOS Hub Setup Script

set -euo pipefail

echo "🚀 Setting up EdenOS Hub..."

# Check if we're in the right directory
if [ ! -f "package.json" ]; then
    echo "❌ Please run this script from the edenos-hub98 directory"
    exit 1
fi

# Install dependencies
echo "📦 Installing dependencies..."
npm install

# Build the project
echo "🔨 Building project..."
npm run build

echo "✅ Setup complete!"
echo ""
echo "Next steps:"
echo "1. Update infra/aws/terraform.tfvars with your values"
echo "2. Set up GitHub secrets: AWS_ACCOUNT_ID, CDN_DOMAIN, CLOUDFLARE_ZONE_ID, CLOUDFLARE_API_TOKEN"
echo "3. Deploy infrastructure: cd infra/aws && terraform apply"
echo "4. Run 'Sync Terraform Outputs to GitHub Secrets' workflow"
echo "5. Deploy to AWS using the GitHub Actions workflow"
echo ""
echo "For GitHub Pages (immediate): just push to main branch"
echo "For AWS (production): use the blue/green deployment workflow"

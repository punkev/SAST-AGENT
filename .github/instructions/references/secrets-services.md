# Integrations and service credentials

## 3. Webhook & Message Signing Secrets

- **Stripe Webhook Secret**: `whsec_[0-9a-zA-Z]{32,}`
- **GitHub Webhook Secret**: `(?i)(github_webhook|webhook_secret|hub_signature)\s*[:=]\s*["'][a-zA-Z0-9_\-]{16,}["']`
- **Shopify Shared Secret**: `shpss_[0-9a-fA-F]{32}`
- **Slack Signing Secret**: `(?i)(slack_signing_secret|signing_secret)\s*[:=]\s*["'][0-9a-fA-F]{32}["']`
- **Razorpay Key Secret**: `(?i)(razorpay_secret|key_secret)\s*[:=]\s*["'][0-9a-zA-Z]{24}["']`

## 4. Cloud, Infrastructure & SaaS Credentials

### Cloud Platform Credentials
- **AWS Access Key ID & Secret Key**:
  - `(AKIA|ASIA|AROA|AIDA)[0-9A-Z]{16}`
  - `(?i)aws_secret_access_key\s*[:=]\s*["'][0-9a-zA-Z\/+]{40}["']`
- **Google Cloud API Key & Service Accounts**:
  - `AIza[0-9A-Za-z\\-_]{35}`
  - `"type":\s*"service_account"`, `"private_key_id":\s*"[0-9a-f]{40}"`
- **Azure Tenant / Client Secrets**:
  - `(?i)(azure|client_secret|tenant_id)\s*[:=]\s*["'][0-9a-fA-F-]{36}["']`
- **Kubernetes & Terraform Tokens**:
  - `(?i)k8s_token\s*[:=]\s*["']eyJh[a-zA-Z0-9_\-\.]+["']`

### API & SaaS Platform Tokens
- **GitHub Personal Access Tokens**: `ghp_[0-9a-zA-Z]{36}`, `github_pat_[0-9a-zA-Z_]{82}`, `gho_[0-9a-zA-Z]{36}`
- **GitLab Personal Access Token**: `glpat-[0-9a-zA-Z\\-_]{20,}`
- **Slack Tokens**: `xoxb-[0-9]{11,13}-[0-9]{11,13}-[a-zA-Z0-9]{24}`, `xoxp-[0-9]{11,13}-[0-9]{11,13}-[a-zA-Z0-9]{24}`
- **Slack Webhook URL**: `https:\/\/hooks\.slack\.com\/services\/T[a-zA-Z0-9_]+\/B[a-zA-Z0-9_]+\/[a-zA-Z0-9_]+`
- **Stripe API Keys**: `sk_live_[0-9a-zA-Z]{24,34}`, `rk_live_[0-9a-zA-Z]{24,34}`
- **Twilio Credentials**: `AC[a-f0-9]{32}`, `(?i)twilio(.{0,20})?['"][a-f0-9]{32}['"]`
- **SendGrid API Key**: `SG\.[a-zA-Z0-9_\-\.]{66}`
- **OpenAI API Key**: `sk-[a-zA-Z0-9]{48}`, `sk-proj-[a-zA-Z0-9_\-]{80,}`

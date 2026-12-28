# Concern 3C: DevOps Engineer Bot & Dev -> Staging -> Prod Hosting

**Breadcrumb:** [Home (Index)](./index.md) > **5. DevOps & Hosting**
**Navigation:** [Home (Index)](./index.md) | [1. Budget](./01-budget-and-cost.md) | [2. Team Architecture](./02-team-architecture.md) | [3. Web Dev & Critique](./03-web-dev-and-critique-pipeline.md) | [4. Release Cybersecurity](./04-release-cybersecurity-audit.md) | **5. DevOps & Hosting** | [6. Releases, Security & Clients](./06-releases-security-and-clients.md) | [Standalone Web Viewer](./site.html)

*Version: `v1.0.0` | Updated: `2026-12-21 23:25:00 EST (America/Detroit)`*

In 2026, the deciding criterion for hosting when AI coding agents automate deployments is no longer raw deploy speed—it is **governed API access**: scoped per-environment tokens, environment isolation, immutable audit logs, post-deploy smoke tests, and instant rollback.

## 1. Automated Dev -> Staging (Cyber Arena) -> Prod Workflow Diagram

```mermaid
flowchart LR
    PR["PR Merged to dev\n(Tests + Critic Green)"] --> DevBot["devops-bot (Scoped Dev Token)\nAuto-Deploy Dev Preview"]
    DevBot --> DevEnv["DEV Environment\nHostinger KVM + Coolify/Dokploy\n(or Railway Preview)"]
    DevEnv -->|"Release Cycle Planned"| StageDeploy["devops-bot (Scoped Staging Token)\nDeploy Release Candidate"]
    StageDeploy --> StageEnv["STAGING Environment\nIsolated DB, Zero Prod Secrets"]
    StageEnv --> Cyber["Release-Gate Cyber Audit\nSemgrep MCP + MiMo-V2.6 + DeepSeek V4.1"]
    Cyber -- "Vulns Found" --> Fix["Architect Fix -> Re-Test"]
    Fix --> StageDeploy
    Cyber -- "Zero Criticals + US Lead Approval" --> ProdDeploy["devops-bot (GitHub Actions / Prod Token)\nBlue-Green Deploy + Smoke Test"]
    ProdDeploy --> ProdEnv["PRODUCTION Environment\nProtected main + Auto-Rollback"]
```

## 2. Hosting Comparison: Keep Hostinger vs. Best Alternatives for Nous Hermes

Because you **already use Hostinger**, upgrading to **Hostinger KVM 2 / KVM 4 + Coolify or Dokploy** is your highest-ROI foundation—eliminating per-seat PaaS taxes while giving `devops-bot` a clean REST/MCP API:

| Hosting Option | Monthly Cost (5-Dev Team) | Agent Automation & API | Strengths | Watch-Outs |
| :--- | :--- | :--- | :--- | :--- |
| **Hostinger KVM 2/4 + Coolify** *(Recommended Primary)* | **\$10-\$25/mo** (\$0 per-seat fee; 1-click Ubuntu 24.04 template) | **Coolify REST API + MCP**, GitHub webhooks, Traefik TLS | 100% Apache 2.0, native Cloudflare Tunnels, Postgres/Redis/ClickHouse included, unlimited seats | Avoid `KVM 1` (4 GB RAM OOMs on `next build`); use 8 GB+ RAM (`KVM 2`+) + 2-4 GB NVMe swap; check renewal pricing |
| **Hostinger KVM 2/4 + Dokploy** *(Lighter Alternative)* | **\$10-\$25/mo** (\$0 per-seat fee; 1-click template) | **Dokploy Swagger API + MCP**, Docker Swarm rolling rollback | Idles under 2% CPU, cleaner Next.js/TS UI, built-in Docker Swarm multi-node + registry rollback | Some advanced features (preview deploys, multi-server) use source-available license |
| **Railway Pro** *(Best Managed Zero-Ops)* | **\$20/mo workspace** (unlimited seats + metered RAM/CPU) | Clean CLI/GraphQL API + instant GitHub PR previews | Zero Linux ops, sleeping staging environments, native Postgres/Redis | Metered bills scale linearly for always-on RAM-heavy containers |
| **Vercel Pro** *(Edge Next.js Only)* | **\$100/mo** (\$20/seat x 5 deploying devs) + external DB | Native GitHub PR previews + Vercel CLI/API | Gold-standard Next.js edge CDN & zero-config previews | Expensive per-seat tax; requires external Neon/Supabase Postgres |
| **Fly.io / Render Pro** | Fly metered (\$2.19+/app); Render **\$25/mo** workspace | `flyctl` / Render REST API + Blueprints | Strong containerized full-stack & multi-region routing | Separate managed Postgres charges on Render |
| **Qovery / Northflank (BYOC)** | Custom / \$12+ metered | Scoped per-env RBAC tokens, Terraform, audit logs | Best if moving into your own AWS/GCP account with strict enterprise RBAC | Overkill for a lean 5-dev team today |

## 3. Best Practices for the `devops-bot` Hermes Agent Role

1. **Never Give `devops-bot` Root SSH or Shared Prod Keys:** Authenticate `devops-bot` exclusively via **environment-scoped Coolify/Dokploy API tokens** or **GitHub Actions `workflow_dispatch`** (where Prod secrets live strictly inside GitHub Environments requiring manual approval from the US Tech Lead).
2. **Isolate Environments Strictly:**
   - **Dev (`dev.yourdomain`):** Auto-deploys on merge to `dev` or PR labels; disposable seeded database.
   - **Staging (`staging.yourdomain`):** Mirrors Prod containers, **zero production credentials or real customer PII**, hosts the release-gate **non-gated cybersecurity adversarial audit** (`sec-auditor` + Semgrep + Playwright + Garak/Promptfoo).
   - **Production (`app.yourdomain`):** Protected `main` branch; `devops-bot` opens the release tag/PR and triggers deploy **only after human thumbs-up**, immediately runs automated HTTP/Playwright health & smoke checks, and executes automatic container-image rollback if any health check fails.
3. **Separate Credentials via Doppler or Scoped `.env`:** Store deployment tokens in Doppler or environment-scoped `.env` files with `permissions.deny` blocking `dev` and `critic` agents from reading deploy tokens.

## 4. Ready-to-Use `devops-bot` Hermes Profile (`~/.hermes/profiles/devops-bot/config.yaml`)

```yaml
# ~/.hermes/profiles/devops-bot/config.yaml
# Scoped deployment bot: Dev/Staging auto-deploy + human-gated Prod promotion & rollback

providers:
  deepinfra:
    api: https://api.deepinfra.com/v1/openai
    api_key: ${DEEPINFRA_API_KEY}

model:
  provider: deepinfra
  default: deepseek-ai/DeepSeek-V4.1-Flash

fallback_providers:
  - provider: anthropic
    model: claude-sonnet-5-6

# Pin low effort on Sonnet fallback for fast, deterministic deploy/smoke-test execution
agent:
  reasoning_effort: low

# Optional: connect Coolify or Dokploy MCP server with environment-scoped API token
# mcp_servers:
#   coolify:
#     command: npx
#     args: ["-y", "coolify-mcp-server"]

compression:
  enabled: true
  threshold: 0.50
  threshold_tokens: 60000
```

## Source References

- [DevBrid — Hostinger VPS + Coolify vs. Vercel, Railway & Render (2026)](https://devbrid.com/insights/hostinger-vps-coolify-vs-vercel-railway-render-2026)
- [Shubhodey — Coolify vs. Dokploy Tested With AI Agents & MCP (Dec 2026)](https://medium.com/@shubhodey/coolify-vs-dokploy-my-honest-comparison-after-testing-both-with-claude-code-and-mcp-a247029bb6c9)
- [Qovery — AI Agent Deployment Platforms: Governed API Access & Per-Env RBAC](https://www.qovery.com/blog/best-platforms-deploying-ai-agents-production)
- [xCloud — Railway Alternatives 2026: 9 Platforms Compared](https://xcloud.host/best-railway-alternatives/)
- [Lead Gen Jay — Full Hermes AI Employee Setup on VPS with Doppler (YouTube)](https://www.youtube.com/watch?v=YHAoNaYW-Dk)

---

**Navigation:** [<- 4. Release Cybersecurity](./04-release-cybersecurity-audit.md) | [Home (Index)](./index.md) | **5. DevOps & Hosting** | [Next: 6. Releases, Security & Clients ->](./06-releases-security-and-clients.md) | [Standalone Web Viewer](./site.html) | [Version History](./version_history.md) | [404 Page](./404.md)

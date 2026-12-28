# MAEGA TEAM — Complete Nous Hermes Setup & Engineering Playbook

*Version: `v1.5.0` | Updated: `2026-12-28 11:55:00 EST (America/Detroit)` | Zero-PII Public Reference | Interlinked GitHub Pages Documentation*

Complete from-scratch setup guide for **MAEGA TEAM** (3 Philippines developers on M1/M2 MacBook Airs + 1 Philippines developer on an M4 MacBook Pro + 1 US technical lead/manager on an M4 Pro MacBook Pro) running **Nous Hermes Agent (`v1.1.2` Stable)** across thin-client Cloud agents, local machines, mobile Tailscale clients, and Hostinger + Coolify/Dokploy environments.

## Live Site & Web Documentation Hub

- [Live GitHub Pages Site (`geminiagaloos.github.io/maega-hermes-docs/`)](https://geminiagaloos.github.io/maega-hermes-docs/)
- [Concern 4: Releases, Skill Security, Native Clients & Mobile Tailscale (`06-releases-security-and-clients.html`)](https://geminiagaloos.github.io/maega-hermes-docs/06-releases-security-and-clients.html)
- [Interactive Standalone Web Viewer (`site.html`)](https://geminiagaloos.github.io/maega-hermes-docs/site.html)
- [Full Web Documentation Hub (`index.md`)](./index.md) — Primary GitHub Pages entry point featuring full navigation bars, architecture overview, and official references.

## Interlinked Documentation Directory

| Concern / File | Description |
| :--- | :--- |
| [Home / Documentation Hub (`index.md`)](./index.md) | Primary GitHub Pages landing page with concern-based map, architecture diagram, and primary reference links |
| [01. Budget & Cost Architecture (`01-budget-and-cost.md`)](./01-budget-and-cost.md) | Shared Org Credits vs. Plus/Super/Ultra, M1/M2 Cloud-first budget math, DeepSeek V4.1-Flash + Claude Opus 5.6 `high` effort-trap math, and per-member caps |
| [02. 5-Person Team Architecture & Roadmap (`02-team-architecture.md`)](./02-team-architecture.md) | Nous Portal `MAEGA TEAM` org, Groups, M1/M2 Air thin-client Cloud + `hermes machines` SSH vs. M4 Pro local setup, release analysis, and Canary upgrade plan |
| [03. Web App Dev & Critique Pipeline (`03-web-dev-and-critique-pipeline.md`)](./03-web-dev-and-critique-pipeline.md) | Strict maker-checker separation, specialized critique lanes, anti-looping prompts, quality metrics against silent decay, role configs, and YouTube research |
| [04. Release-Gate Cybersecurity Audit (`04-release-cybersecurity-audit.md`)](./04-release-cybersecurity-audit.md) | Release-only Staging security flow, non-gated high-performance models (MiMo-V2.6, DeepSeek-V4.1-Flash, Semgrep MCP), CyberGym, gated model paths, and YouTube research |
| [05. DevOps Bot & Hosting Architecture (`05-devops-and-hosting.md`)](./05-devops-and-hosting.md) | `devops-bot` Hermes profile, Hostinger KVM + Coolify/Dokploy vs. Railway/Vercel/Fly.io, and Dev -> Staging -> Prod promotion and rollback workflow |
| [06. Releases, Skill Security, Native Clients & Mobile Tailscale (`06-releases-security-and-clients.md`)](./06-releases-security-and-clients.md) | December 2026 `v1.0.0`–`v1.1.2` + Canary release ledger, `skills.sh`/`ClawHub` removal & 350-repo revocation blocklist, Caffeinated Code `Hermes` vs. Official `v1.1.2` 30-day sentiment, and iPhone-to-MacBook Pro Tailscale setup |
| [M1/M2 Air Thin-Client Onboarding Script (`scripts/onboard_m1_m2_thin_client.sh`)](./scripts/onboard_m1_m2_thin_client.sh) | Automated macOS Apple Silicon RAM check, thin-client `config.yaml`, `.env.example` hygiene, and Hostinger KVM 4 SSH setup |
| [Interactive Standalone Web Viewer (`site.html`)](./site.html) | Single-file interlinked web version with live Mermaid diagrams that opens directly in any browser outside GitHub |
| [Version History (`version_history.md`)](./version_history.md) | Chronological SemVer release log (America/Detroit EST/EDT) |
| [Custom 404 Page (`404.md`)](./404.md) | GitHub Pages fallback page (`/404.html`) linking back to the documentation hub |

## End-to-End Architecture Overview

```mermaid
flowchart LR
    Org["Nous Portal: MAEGA TEAM\nHermes v1.1.2 + Per-Member Caps"] --> Dev["Dev Loop (3 M1/M2 Air Cloud-First + 1 M4 Pro + US Lead)\nDeepSeek V4.1-Flash + Opus 5.6 Architect"]
    Dev --> Critic["Read-Only Cross-Family Critics\nGPT-6.1 Sol / GPT-6.3 Astra (Max 2-3 Loops)"]
    Critic -->|"All Tests + P0/P1 Clean"| Stage["Staging Release Gate\nHostinger KVM + Coolify/Dokploy"]
    Stage --> Sec["Non-Gated Cyber Adversarial Audit\nSemgrep MCP + MiMo-V2.6 + DeepSeek V4.1"]
    Sec -->|"Zero Criticals + Human Thumbs-Up"| Prod["Production Deploy\ndevops-bot (Scoped Token + Smoke Test)"]
```

## Official Primary References

- [NousResearch/hermes-agent GitHub Releases (`v1.1.2`)](https://github.com/NousResearch/hermes-agent/releases)
- [Nous Hermes Agent Documentation](https://hermesagent.com/docs)
- [Nous Hermes Agent Mobile Guide](https://hermesagent.com/docs/user-guide/mobile)
- [Nous Portal Cloud & Pricing](https://portal.nousresearch.com/cloud)
- [Nous Portal Compare](https://portal.nousresearch.com/compare)
- [Anthropic Claude Platform Pricing](https://platform.claude.com/docs/en/about-claude/pricing)
- [DeepSeek API Models & Pricing](https://api-docs.deepseek.com/quick_start/pricing/)

## Repository Notes

- **GitHub Pages Entry Point:** GitHub Pages serves [`index.md`](./index.md) at the site root (`/`), while this `README.md` serves as the GitHub repository landing hub.
- **Configuration:** Jekyll settings, relative link rewriting (`jekyll-relative-links`), and CWE-548 `exclude:` rules are defined in [`_config.yml`](./_config.yml).

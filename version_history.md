# Version History (`hermes-maega-dev-setup`)

**Breadcrumb:** [Home (Index)](./index.md) > **Version History**
**Navigation:** [Home (Index)](./index.md) | [1. Budget](./01-budget-and-cost.md) | [2. Team Architecture](./02-team-architecture.md) | [3. Web Dev & Critique](./03-web-dev-and-critique-pipeline.md) | [4. Release Cybersecurity](./04-release-cybersecurity-audit.md) | [5. DevOps & Hosting](./05-devops-and-hosting.md) | [Standalone Web Viewer](./site.html) | **Version History**

*Lazy-loaded changelog — never pre-loaded on routine agent turns.*

| Version | Updated (America/Detroit) | Summary of Changes |
| :--- | :--- | :--- |
| `v1.3.0` | `2026-12-22 06:28:00 EST` | Renamed skill (`hermes-maega-dev-setup`), org references (`MAEGA TEAM`), onboarding script defaults (`maega-kvm4-build`), and dedicated public Zero-PII GitHub Pages repository (`GeminiAgaloos/maega-hermes-docs`) across all 12 files. |
| `v1.2.0` | `2026-12-22 05:10:00 EST` | Added executable M1/M2 MacBook Air thin-client onboarding script (`scripts/onboard_m1_m2_thin_client.sh` with hardware/RAM check, Ollama/Docker warnings, `v1.0.8` thin-client `config.yaml`, `.env.example` `chmod 600`, and Hostinger KVM 4 `hermes machines` SSH registration); published dedicated public Zero-PII GitHub Pages repository (`GeminiAgaloos/maega-hermes-docs`) with Jekyll `_config.yml` (CWE-548 `exclude:`) and GitHub Actions Pages workflow. |
| `v1.1.0` | `2026-12-22 03:25:00 EST` | Updated runtime baseline to **Nous Hermes Agent `v1.0.8` Stable** (Dec 19, 2026, commit `a6a7059`, 416 PRs: Shared Projects, Copy Agent to Cloud, staggered cron, HMAC webhook queues, shell hooks, 5 auto-waived Linux Desktop E2E shards); added **Future Upgrades & Canary Roadmap** (`v1.1.0` shared-chat safety controls from Canary `20261221`, slow SSH gateway recovery, `ai-usage-strip`, `Hermes Evolution`); refactored Philippines team architecture & budget into **Tier A (3 M1/M2 MacBook Airs -> Cloud-first thin clients + Hostinger KVM 4 SSH via `hermes machines`)** vs. **Tier B (1 M4 MacBook Pro + US M4 Pro Lead -> heavy local + Cloud)**. |
| `v1.0.0` | `2026-12-21 23:25:00 EST` | Initial creation: complete from-scratch Nous Hermes setup for `MAEGA TEAM` (4 PH devs + 1 US lead) separated into 5 concern docs + standalone HTML web viewer (`site.html`) + `404.md` + Tier 1 agent brief (`hermes_dev_agent_brief.md`), covering budget/effort-trap math (`DeepSeek-V4.1-Flash-1214`, `Claude Opus 5.6 high`, `Sonnet 5.6 low/med`), 5-person org topology, critique-heavy maker-checker pipeline, release-gate non-gated cybersecurity auditing (`MiMo-V2.6-Flash`/`Pro`, `DeepSeek-V4.1-Flash`, `Semgrep MCP`), `devops-bot` + Hostinger KVM + Coolify/Dokploy hosting, and curated 2026 YouTube research. |

---

**Navigation:** [<- Home (Index)](./index.md) | [5. DevOps & Hosting](./05-devops-and-hosting.md) | [Standalone Web Viewer](./site.html) | [404 Page](./404.md)

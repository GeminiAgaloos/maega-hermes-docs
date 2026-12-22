# Concern 1: Budget & Cost Architecture

**Breadcrumb:** [Home (Index)](./index.md) > **1. Budget & Cost**
**Navigation:** [Home (Index)](./index.md) | **1. Budget** | [2. Team Architecture](./02-team-architecture.md) | [3. Web Dev & Critique](./03-web-dev-and-critique-pipeline.md) | [4. Release Cybersecurity](./04-release-cybersecurity-audit.md) | [5. DevOps & Hosting](./05-devops-and-hosting.md) | [Standalone Web Viewer](./site.html)

*Version: `v1.1.0` | Updated: `2026-12-22 03:25:00 EST (America/Detroit)`*

This page separates all financial, subscription, token-routing, and spend-cap decisions for **MAEGA TEAM** (5 developers: 3 in the Philippines on older M1/M2 MacBook Airs + 1 in the Philippines on an M4 MacBook Pro + 1 US tech lead on an M4 Pro MacBook Pro).

## 1. Why There Is No Shared \$100 Super or \$200 Ultra Plan

- **Individual-Only Subscriptions:** Nous Portal Plus (\$20/mo), Super (\$100/mo = 5x Plus), and Ultra (\$200/mo = 10x Plus) are strictly single-person plans under Nous Research Terms of Service, each including only **1 Hermes Cloud agent** (4 GB RAM / 25 GB disk on Plus; 4 GB / 100 GB on Super; 8 GB / 100 GB on Ultra).
- **Linear Scaling & API Key Rule:** Higher tiers scale usage strictly linearly with zero multi-user discount, and **API keys always bill pay-as-you-go credits** rather than tapping a personal plan's included allowance.
- **Why \$20/Seat Plus Fails for Heavy Web App Dev:** Every Hermes turn carries **12K-14K input tokens** before your message arrives (8K-10K tool schemas + 2K-3K system prompt + 1K-5K memory). Heavy developers hit Plus daily/weekly limit resets multiple times per week, and a 4 GB Cloud container triggers out-of-memory kills during `next build` + TypeScript + Playwright test runs.

## 2. Cost Flow & Circuit-Breaker Architecture (M1/M2 Air Cloud-First Adjusted)

```mermaid
flowchart TD
    Pool["MAEGA TEAM Shared Org Balance\n($160-$195/mo Balanced via Stripe)"] --> Caps["Per-Member Monthly Hard Caps\nUS Lead/Admins: $30-$40 | M1/M2 Cloud Devs: $20-$30 | M4 Pro Dev: $15-$20"]
    Caps --> CloudOps["Shared Always-On Cloud (1-2 Agents)\n~$17/mo each (coordinator + devops-bot)"]
    Caps --> CloudDevs["3 M1/M2 Air Hosted Dev Cloud Agents\n~$6-$10/mo each (scale-to-zero when idle)"]
    BYOK["Direct BYOK Keys (Remote APIs Only)\n80% DeepSeek V4.1-Flash + 15% Opus 5.6 + 5% OpenAI Critic"] --> Split["Execution Split:\nM1/M2 Airs -> Cloud + KVM 4 SSH | M4 Pro -> Local + Cloud"]
    Split --> Release["Release-Only Staging Cyber Audit\nNon-Gated MiMo-V2.6 + DeepSeek + Free Semgrep MCP"]
```

## 3. Model Pricing & The December 21, 2026 Effort-Trap Math

Two December 2026 releases fundamentally change the cost-vs-intelligence frontier:

| Model (API ID) | Price / 1M Tokens (In / Out / Cache Hit) | Context / Max Out | Optimal Team Role & Effort |
| :--- | :--- | :--- | :--- |
| **DeepSeek-V4.1-Flash-1214** (`deepseek-flash`) | \$0.15 / \$0.60 / \$0.003 off-peak (\$0.30 / \$1.20 peak; DeepInfra \$0.098 / \$0.294) | 1M / 384K | **Tier 1 Builder (75-80% turns):** Beats V4 Pro on 14/16 benchmarks at 3.3x-7.3x lower cost; adds vision & 2,500 concurrency |
| **Claude Sonnet 5.6** (`claude-sonnet-5-6`) | \$2.00 / \$10.00 / \$0.10 | 1M / 128K | **Tier 2 `/review` (`low`/`medium` ONLY):** \$0.55-\$0.73/task; never crank to `high`/`xhigh` |
| **Claude Opus 5.6** (`claude-opus-5-6`) | \$4.00 / \$20.00 / \$0.20 | 1M / 128K | **Tier 3 Architect (`high` default):** \$2.12/task (AA 61.2) ties GPT-6.3 Astra `max` (\$8.06) for ~4x less; use `/reasoning xhigh` (\$3.35) on demand; skip `max` (\$11.37) |
| **OpenAI GPT-6.1 Sol / GPT-6.3 Astra** | Standard API or ChatGPT Business (\$20-\$25/seat) | 256K+ | **Cross-Family Bug Critic:** Catches ~10% more bugs via model inversion vs. Claude |
| **Xiaomi MiMo-V2.6-Flash / Pro** (MIT) | Open weights / ~\$0.10-\$0.30 API | 1M | **Release-Gate Cyber Auditor:** 95.1% / 94.0% self-reported on CyberGym; non-gated |

### Why Philippines + US Team Geography & M1/M2 Cloud Offload Stay Affordable

- **Zero Local GPU/RAM Upgrade Required for M1/M2 Airs:** Because all inference runs over remote APIs (`DeepSeek-V4.1-Flash`, `Opus 5.6`, `GPT-6.1 Sol`) and Hermes Cloud agents **scale to zero when idle**, giving the 3 M1/M2 MacBook Air developers hosted Hermes Cloud agents adds only **~\$18-\$30/mo total** across all 3 seats during active Philippine business hours (instead of forcing \$4,500+ in immediate laptop upgrades).
- **Heavy Build Offload Without Expensive Cloud Containers:** Instead of paying for large 24/7 Hermes Cloud VMs for `next build` / Docker / Playwright, point the M1/M2 Airs to a single shared **Hostinger KVM 4 (16 GB RAM)** via `hermes machines` (SSH) for **~\$15-\$25/mo flat** (zero per-seat fee).
- **Off-Peak Window Alignment:** DeepSeek's 50% off-peak discount applies outside 01:00-04:00 and 06:00-10:00 UTC Mon-Fri, making **US East Coast 9:00 AM-6:00 PM EST 100% off-peak** and Philippines evening/late-night batch jobs 50% cheaper.

## 4. Monthly Budget Scenarios (5-Person Team — M1/M2 Cloud-First Adjusted)

| Tier | Shared + M1/M2 Hermes Cloud + Tools | BYOK Model APIs (5 Devs) | Hosting (Hostinger KVM 2/4) | Total Monthly Est. |
| :--- | :--- | :--- | :--- | :--- |
| **Lean (Shared Cloud + KVM SSH)** | \$45 (1 shared ops + 3 idle-sleeping dev Cloud agents) | \$45-\$65 (mostly Flash + minimal Opus) | \$15-\$20 | **\$105-\$130/mo** |
| **Balanced (Recommended)** | \$70 (2 shared ops + 3 active M1/M2 dev Cloud agents + tools) | \$80-\$95 (80% Flash / 15% Opus `high` / 5% Critic) | \$20-\$25 (KVM 4) | **\$170-\$190/mo** |
| **Heavy Sprint (Full-Stack)** | \$90 (2 shared ops + 3 heavy Cloud agents + browser tools) | \$160-\$190 (2x heavy daily coding + releases) | \$25-\$40 | **\$275-\$320/mo** |

## 5. Mandatory Financial Guardrails

1. **Replace the \$5.00 Default Cap Immediately:** Raise `MAEGA TEAM` caps to **\$30-\$40** for US Lead / Admins, **\$20-\$30** for M1/M2 Cloud-first developers (who draw Cloud container credits), and **\$15-\$20** for the M4 MacBook Pro developer.
2. **Never Trust Hermes Local Spend Logs Alone:** Public audits found Hermes's internal tracker captured only **44%-58%** of actual Nous Portal wallet deductions, and a single runaway loop burned \$19.30 in one day. Treat Nous Portal's **Usage** dashboard and hard caps as the sole billing source of truth (and evaluate the `ai-usage-strip` plugin once promoted to Stable).
3. **Cap Context Compression Early:** Set `compression.threshold_tokens: 80000` on DeepSeek (1M window) and `100000` on Opus 5.6 so long coding threads compact before burning 500K-token turns.

## Source References

- [Nous Portal Cloud Pricing](https://portal.nousresearch.com/cloud)
- [Nous Portal Compare & Billing Rules](https://portal.nousresearch.com/compare)
- [DreamHost Hermes Agent Monthly Cost Study](https://www.dreamhost.com/guides/hermes-agent/hermes-agent-monthly-cost/)
- [DeepSeek API Models & Pricing](https://api-docs.deepseek.com/quick_start/pricing/)
- [Anthropic Claude API Pricing](https://platform.claude.com/docs/en/about-claude/pricing)
- [Finout Claude Opus 5.6 Effort & Cost Analysis](https://www.finout.io/blog/claude-opus-5-6-pricing)
- [Fello AI Claude Sonnet 5.6 Effort Benchmarks](https://felloai.com/claude-sonnet-5-6/)

---

**Navigation:** [<- Home (Index)](./index.md) | **1. Budget** | [Next: 2. Team Architecture ->](./02-team-architecture.md) | [Standalone Web Viewer](./site.html) | [404 Page](./404.md)

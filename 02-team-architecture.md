# Concern 2: 5-Person Development Team Architecture & v1.0.8 Upgrade Plan

**Breadcrumb:** [Home (Index)](./index.md) > **2. Team Architecture**
**Navigation:** [Home (Index)](./index.md) | [1. Budget](./01-budget-and-cost.md) | **2. Team Architecture** | [3. Web Dev & Critique](./03-web-dev-and-critique-pipeline.md) | [4. Release Cybersecurity](./04-release-cybersecurity-audit.md) | [5. DevOps & Hosting](./05-devops-and-hosting.md) | [Standalone Web Viewer](./site.html)

*Version: `v1.3.0` | Updated: `2026-12-22 06:28:00 EST (America/Detroit)`*

Step-by-step architectural setup from scratch for **MAEGA TEAM** (3 Philippines developers on older M1/M2 MacBook Airs + 1 Philippines developer on an M4 MacBook Pro + 1 US technical lead/manager on an M4 Pro MacBook Pro) running **Nous Hermes Agent `v1.0.8` Stable**.

## 1. Hardware-Tiered Team Topology Diagram

```mermaid
flowchart TB
    subgraph Portal["Nous Portal Org: MAEGA TEAM"]
        Billing["Shared Stripe Credit Balance\n+ Per-Member Caps"]
        Groups["Org Groups:\ncore-admins | web-devs | shared-ops"]
        TG["Team Gateway + Portal MCP\nShared Projects (v1.0.8)"]
    end

    subgraph Cloud["Hosted Hermes Cloud Machines (Scale-to-Zero)"]
        Coord["Shared Ops Agents\ncoordinator-agent + devops-bot"]
        DevCloud["3 PH M1/M2 Dev Cloud Agents\n(Copy Agent to Cloud in v1.0.8)"]
    end

    subgraph RemoteSSH["Shared Remote Build Node (Hostinger KVM 4)"]
        KVM["16 GB RAM Ubuntu 24.04\nhermes machines SSH Target\n(next build + Docker + Playwright)"]
    end

    subgraph Local["5 Developer Laptops (Hardware-Tiered)"]
        Air["3 PH Devs (M1/M2 MacBook Air)\nThin Client: Hermes Desktop v1.0.8\nZero Local Models / Zero Local Docker"]
        M4PH["1 PH Dev (M4 MacBook Pro)\nHeavy Local: Worktrees + Docker + Cloud"]
        Lead["1 US Lead (M4 Pro 24 GB)\nArchitect + Canary Lab + Consequentialist Sydneysider"]
    end

    Portal --> Cloud
    Air -->|"Primary Runtime"| DevCloud
    Air -->|"Heavy Builds via hermes machines"| KVM
    M4PH <-->|"Local + Shared Projects"| Cloud
    Lead <-->|"Local + Cloud"| Cloud
```

## 2. Step-by-Step Setup From Scratch (Hardware-Tiered)

### Phase 1: Configure Nous Portal Org (`MAEGA TEAM`)
1. **Top Up Org Balance:** Add an initial **\$75-\$100 balance** via Stripe in **Billing** (covers shared ops agents plus scale-to-zero Cloud agents for the 3 M1/M2 MacBook Air devs).
2. **Set Hardware-Aware Spend Caps:** Raise the default cap from \$5.00 to **\$20-\$30** for M1/M2 Cloud-first developers, **\$15-\$20** for the M4 MacBook Pro developer, and **\$30-\$40** for the US Lead / Admins.
3. **Create 3 Groups (under Team -> Groups):**
   - `core-admins`: US Tech Lead + 2 Team Admins (controls shared Cloud agents, staging release gates, and spend caps).
   - `web-devs`: All 4 Philippines developers + US Lead (access to shared projects, Portal MCP, and Team Gateway).
   - `shared-ops`: Service/bot group for 24/7 shared Cloud agents (`coordinator-agent`, `devops-bot`).

### Phase 2: Configure Tier A — Older M1/M2 MacBook Airs (3 Philippines Developers)
Older M1/M2 MacBook Airs (especially 8 GB unified memory models) throttle or OOM when running local LLM weights (`Inkling 2 Mini` requires 16 GB+), local Docker Compose stacks, and Playwright browsers simultaneously. Configure them as **lightweight thin clients**:
1. **Install Hermes Desktop `v1.0.8` Stable (Apple Silicon DMG):** Keep **Update channel = Stable** and enable **Prepare updates in the background**. Do **not** install Ollama/local LLMs or heavy local Docker Desktop containers.
2. **Connect Directly to Hosted Hermes Cloud Agents:** Use `v1.0.8`'s **Copy Agent to Cloud** and **Shared Projects** features so each M1/M2 Air developer chats in Hermes Desktop locally while execution runs on their idle-sleeping **Hermes Cloud agent** (identical to how `Consequentialist Sydneysider` connects in Hermes Desktop Settings -> Machines).
3. **Offload Heavy Builds via `hermes machines` (SSH):** Register a shared **Hostinger KVM 4 (16 GB RAM)** or staging dev box as a named SSH machine (`hermes machines`) so M1/M2 Air devs run `next build`, Docker, and Playwright tests remotely without touching their 8 GB laptop RAM.
4. **Remote API BYOK Only:** Route all LLM turns to remote endpoints (`DeepSeek-V4.1-Flash` via DeepInfra/DeepSeek, `Claude Opus/Sonnet 5.6`, `GPT-6.1 Sol`). Keep `~/.hermes/.env` strictly local (never committed to Git).
5. **Run the Automated Thin-Client Onboarding Script:** Execute the bundled [M1/M2 Air Thin-Client Onboarding Script (`onboard_m1_m2_thin_client.sh`)](https://github.com/GeminiAgaloos/maega-hermes-docs/blob/main/scripts/onboard_m1_m2_thin_client.sh) to audit RAM/Ollama/Docker, write the thin-client `~/.hermes/config.yaml`, generate `~/.hermes/.env.example` (`chmod 600`), and register the Hostinger KVM 4 SSH machine:
   ```bash
   # Preview first (zero writes)
   bash onboard_m1_m2_thin_client.sh --dry-run

   # Apply thin-client config and register Hostinger KVM 4 build host
   bash onboard_m1_m2_thin_client.sh --ssh-host <hostinger-kvm4-ip> --ssh-user dev
   ```

### Phase 3: Configure Tier B — M4 MacBook Pro (1 PH Dev) & US M4 Pro Lead
1. **Install Hermes Desktop `v1.0.8` Stable (`Embedded runtime`):** Full local execution + connected Hermes Cloud agents (`Consequentialist Sydneysider`, `coordinator-agent`, `devops-bot`).
2. **Run Heavy Local Loops:** Use isolated **Git worktrees** (`git worktree add ../wt-feature-x feature-x`) for parallel coding streams, local Docker/Postgres/Playwright visual QA, and optional local **Cisco `Foundation-Sec-8B`** SAST triage (`ai-deep-sast`) or `Inkling 2 Mini` local experiments (16 GB+ RAM only).
3. **Sync Configs via Private Git Agent Distribution Repo:** Distribute `config.yaml`, `profiles/*/config.yaml`, `SOUL.md`, and `skills/` across both local machines and Cloud agents with zero `.env` secrets.

## 3. Hermes Agent `v1.0.8` Release Analysis (Dec 19, 2026)

Hermes Agent **`v1.0.8` Stable** (released December 19, 2026; commit `a6a7059`) is a major rollup of **416 merged PRs**, **2,058 non-merge commits**, and **154 closed issues** since `v1.0.7` across CLI, Desktop, Microsoft Store, Docker, and Hermes Cloud.

### High-Impact Capabilities for MAEGA TEAM
- **Shared Projects Across Agents & Copy Agent to Cloud:** Directly enables M1/M2 MacBook Air developers to clone standardized dev profiles onto Hermes Cloud machines alongside existing ops agents and share project workspaces cleanly with the M4 Pro machines.
- **Staggered Cron Starts:** Prevents thundering-herd API spikes when scheduled team digests, PR reminders, or CI checks trigger at the same minute.
- **Webhook Queues (HMAC + `coalesce`):** Queues distinct GitHub/CI webhook events into a single debounced agent run — ideal for `critic` PR triggers and `devops-bot` deploy hooks.
- **Shell Hooks That Wake Idle Sessions (`pre_tool_call`):** Enables deterministic policy enforcement (fail-closed tool blocking) and waking idle Cloud agents on demand.
- **Security & Performance Hardening:** Inline preview frames locked to session workspace (blocks cross-host navigation); managed website blocklists enforced across profiles; slow vault secret pulls no longer stall sibling profiles; faster Desktop session switching, CLI streaming, session search, and compressed-chat resume.

### Known Risk / Caveat in `v1.0.8`
- **5 Auto-Waived Linux Desktop E2E Shards:** Published with 5 failed Linux Desktop core E2E legs (1/10, 3/10, 6/10, 9/10, 10/10) accepted at publish. Because MAEGA TEAM runs **macOS Apple Silicon** on developer laptops and **Docker/Cloud** on servers, exposure is low — still smoke-test one cron job, one HMAC webhook, and one `pre_tool_call` hook after upgrading.

## 4. Future Upgrades & Improvements Roadmap

| Horizon | Target Release / Channel | Key Features to Adopt | Rollout Policy |
| :--- | :--- | :--- | :--- |
| **Immediate (Now)** | `v1.0.8` Stable (`a6a7059`) | Shared Projects, Copy Agent to Cloud, staggered cron, webhook queues, `hermes machines` SSH build offload for M1/M2 Airs | Standardize all 5 laptops + Cloud on Stable; enable `Prepare updates in the background` |
| **Near-Term (Q1 2027)** | `v1.1.0` Stable *(currently previewing in `v1.0.8+canary.20261221`)* | **Shared-chat team safety:** `recall_scope` (per-member session isolation), hiding `/billing` & `/topup` in shared chats, `shared_chat_always: false`, strictest-wins tool policies, `ai-usage-strip` plugin, and **slow SSH gateway recovery (`c9b3fc8b`)** for PH-to-US/EU latency | US Lead tests **Canary side-by-side** on M4 Pro; promote PH devs only after `v1.1.0` hits Stable |
| **Mid-Term (2027)** | `Hermes Evolution` & Hardware Refresh | Paired skill comparator plugin (`Hermes Evolution`) for automated critic-prompt A/B evals; phased migration of M1 8 GB Airs to 16 GB+ Apple Silicon or dedicated KVM 8 remote dev pods | Track critic FP rate (<10%) and Cloud spend/dev monthly before hardware refresh |

### Standard Upgrade Protocol
1. **Snapshot Configs First:** Back up `~/.hermes/config.yaml` and `profiles/` via the Git Agent Distribution repo before any minor/major upgrade.
2. **Pin Docker Tags:** Use `nousresearch/hermes-agent:stable` (never floating Canary tags) on shared Cloud/VPS containers.
3. **One-Click Fleet Update:** Use Hermes Desktop **Settings -> About & Updates -> Update all** (or `hermes update` on CLI) after US Lead clears the release notes.

## Source References

- [NousResearch/hermes-agent GitHub Releases (`v1.0.8`)](https://github.com/NousResearch/hermes-agent/releases)
- [ExplainX — Hermes Agent v1.0.8 Patch Analysis (SSH Machines, Staggered Cron, Webhooks)](https://explainx.ai/blog/hermes-agent-v1-0-8-patch-releases-ssh-machines-staggered-cron-webhooks-december-2026)
- [AstraGPT — Hermes Agent v1.0.8 Technical Audit & Linux E2E Waiver](https://astragpt.net/en/news/hermes-agent-v108/)
- [NextAgent — Hermes Agent v1.0.8 & Canary 20261221 Changelog](https://nextagent.ca/en/updates/hermes)
- [Hermes Agent Configuration Reference](https://hermesagent.com/docs/user-guide/configuration)
- [Tech With Tim — Everything New in Hermes Agent (YouTube)](https://www.youtube.com/watch?v=S8fc9na4pA8)
- [Sharbel A. — Learn 95% of Hermes Agent in 31 Minutes (YouTube)](https://www.youtube.com/watch?v=Ta2wg6xPaY4)

---

**Navigation:** [<- 1. Budget & Cost](./01-budget-and-cost.md) | [Home (Index)](./index.md) | **2. Team Architecture** | [Next: 3. Web Dev & Critique ->](./03-web-dev-and-critique-pipeline.md) | [Standalone Web Viewer](./site.html) | [404 Page](./404.md)

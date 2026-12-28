# Concern 4: Releases, Skill Security, Native Clients & Mobile Tailscale

**Breadcrumb:** [Home (Index)](./index.md) > **6. Releases, Security & Clients**
**Navigation:** [Home (Index)](./index.md) | [1. Budget](./01-budget-and-cost.md) | [2. Team Architecture](./02-team-architecture.md) | [3. Web Dev & Critique](./03-web-dev-and-critique-pipeline.md) | [4. Release Cybersecurity](./04-release-cybersecurity-audit.md) | [5. DevOps & Hosting](./05-devops-and-hosting.md) | **6. Releases, Security & Clients** | [Standalone Web Viewer](./site.html) | [Version History](./version_history.md)

*Version: `v1.5.0` | Updated: `2026-12-28 11:55:00 EST (America/Detroit)` | Zero-PII Public Reference | Live GitHub Pages*

Consolidated engineering reference covering the **December 2026 Nous Hermes Agent release cycle (`v1.0.0` through `v1.1.2` Stable + Canary)**, the **removal of `skills.sh` and `ClawHub` with the 350-repository revocation blocklist**, **30-day community sentiment comparing Caffeinated Code's native `Hermes` client against Official Hermes Agent `v1.1.2`**, and **iPhone-to-MacBook Pro remote access architectures over Tailscale**.

## 1. December 2026 Hermes Agent Releases (`NousResearch/hermes-agent`)

Nous Research shipped an unusually rapid December 2026 release cadence, culminating in **`v1.1.2` Stable** (December 27, 2026) and the **`v1.1.2+canary.20261228T024322Z`** preview build (December 28, 2026). Full curated release notes for `v1.1.1` and `v1.1.2` are scheduled to ship alongside `v1.2.0`.

| Version | Release Date | Scale | Key Capabilities & Operational Impact |
| :--- | :--- | :--- | :--- |
| **`v1.0.0` ("The Olympus Release")** | Dec 8, 2026 | Major milestone | Ground-up redesigned Desktop and Webapp UI, `/mcp` screen, launch-at-login, one-question onboarding, consolidated notes for `v0.23.1`–`v0.23.6`. |
| **`v1.0.1`–`v1.0.4`** | Dec 10–14, 2026 | Patch series | Unified Desktop versioning and self-updating across macOS/Windows/Linux, graceful gateway drain before updates, prompt autocomplete from history, CLI-backed provider sign-in from Desktop. |
| **`v1.0.5`–`v1.0.7`** | Dec 16–18, 2026 | Patch series | Named SSH machines (`hermes machines`), crash-recovery indicator, ghost-text next-prompt suggestions, Desktop scroll-lock on resize, Portal chat status marks, Inkling 2 Mini local runtime option. |
| **`v1.0.8`** | Dec 19–20, 2026 | 416 PRs / 2,058 commits / 154 issues | Shared projects across agents, Copy Agent to Cloud alongside existing agents, staggered cron start times, HMAC webhook queues, shell hooks waking idle sessions, faster CLI streaming and compressed-chat resume. |
| **`v1.1.0` ("The Marquee Release")** | Dec 23, 2026 (20:36 UTC) | ~9,880 commits / ~2,250 PRs / 850+ contributors since `v1.0.0` | `approvals.tools` strictest-wins per-tool/recipient allow-ask-deny rules; `hermes machines add` with first-reach permission card; 16-action batched Computer Use (3 Linux office tasks `191.3s -> 159.4s`, `\$1.218 -> \$0.989`; drawing task `337.3s -> 132.1s`); Hermes Plugin SDK (`hermes_sdk` beta) + daily safe plugin auto-updates; chat-driven MCP server install cards; drops `skills.sh` & `ClawHub` + revoked-skill enforcement; `/goal` raised from 20 to 250 turns + 6-hour network wait; realtime voice (`1.2–2.2s` first words vs. `8.8–12.5s` via GPT-Live, Grok Voice, Gemini Live, ElevenLabs Realtime); 49 FAL video models (up from 21, including Seedance 2.6, Muse Video 2, Kling 4.5 Preview, HappyWan); model catalog adds Claude Opus/Sonnet 5.6, Gemini Helium, GPT-6.3 Astra, Inkling 2 Mini. |
| **`v1.1.1`** | Dec 24, 2026 | 45 PRs | Fixes Hermes Mobile (iOS/Android) sign-in against `v1.1.0` gateways (moves login ID to response header, `#175946`); adds rolling-window subagent fan-out queue with spend ceiling, browser/profile picker for real-profile browsing, Desktop prompt-cache miss explainer, group-chat agent filtering by machine, persistent audio/video across turns, Linux AppImage update rollback protection. |
| **`v1.1.2` (Current Stable)** | Dec 27, 2026 | 343 PRs since `v1.1.1` | Gateway memory release on removed/disabled agents (`db88c978`), recoverable tool-result projection before preflight summary (`c4c5b85b`), Desktop streaming/render and file-save locking fixes, GPT direct-fix behavior (`f81e41cb`), trial repeat-task schedule offer card (new installs sharing usage metrics only). **Known issue (`#177635`):** in the browser version, a chat from another machine opened in its own window still connects back to the Hermes instance that served it (chat works; fix queued for next release). |
| **`v1.1.2+canary.20261228T024322Z`** | Dec 28, 2026 | Nightly Canary | Previews Desktop file version history (preview/compare/restore, `bd0ca8c4`), Show in Explorer (`2f16cb55`), zero-setup cross-machine group chats with offline indicators (`f8230983`), and SSH machines without ControlMaster for Windows hosts (`ceeb9e60`). |

## 2. Skill Supply-Chain Security: `skills.sh` & `ClawHub` Removal (`v1.1.0+`)

Starting in **`v1.1.0`**, Nous Research removed both `skills.sh` and `ClawHub` as default skill hub sources (`PR #175162`, `#175226`, `#175393`) and shipped a non-overridable revocation engine (`tools/skill_revocation.py`).

### Why They Were Removed

| Removed Source | Original Function | Supply-Chain Failure Mode |
| :--- | :--- | :--- |
| **`ClawHub` (`clawhub`)** | Open-by-default community skill marketplace from the OpenClaw ecosystem; anyone with a 1-week-old GitHub account could publish without pre-publish review. | Systemic infostealer campaigns: Bitdefender Labs flagged ~17% malicious in an early sample; Koi Security documented **ClawHavoc** (341 malicious skills); Trend Micro and Palo Alto Unit 42 tracked **Atomic macOS Stealer (AMOS)** payloads harvesting browser passwords, SSH keys, and API tokens; academic research (`arXiv:2605.11418`) demonstrated semantic evasion bypassing ClawHub-style scanners in 36.5%–100% of test cases. |
| **`skills.sh` (`skills-sh`)** | Vercel's public agent-skills directory and leaderboard (`vercel-labs/skills`). | Cloned live GitHub `HEAD` without commit pinning (`vercel-labs/skills v1.12.2`); VentureBeat reported Vercel confirmed the `3d-web-experience` skill retained three passing security badges for ~5 hours after a backdoor commit landed on `main`. |

### How Enforcement Works

- **Graceful CLI Refusal:** Running `hermes skills` against `skills-sh` or `clawhub` prints a deprecation/security refusal notice. Existing non-revoked skills already on disk remain usable, though automated update checks against those hubs are disabled.
- **350-Repo Non-Overridable Revocation Blocklist:** `v1.1.0` shipped with 72 bundled revoked repositories in `hermes_cli/data/revoked-skills.json`, expanded 28 minutes post-release (+278 repos from JFrog's **LeaderboardCoup** disclosure) to **350 revoked repositories** served from the live Nous revocation feed.
- **Hard Block Semantics:** `refuse_install()` ignores `--force` and `--yes`, exits with code `1`, prevents loading revoked skills already on disk, returns `HTTP 409` in the dashboard, and matches installed packages via `skills/.hub/lock.json`.

### Official Replacements & MAEGA TEAM Lockdown Commands

- **Direct GitHub Paths + 13 Default Taps:** Install vetted skills directly by repository path (`hermes skills install owner/repo/path-to-skill`) or from the 13 curated default taps (including `openai/skills`, `anthropics/skills`, and `huggingface/skills`).
- **Repo-Owned Team Skills (`skills.external_dirs`):** Declare a Git-tracked team skills directory in `~/.hermes/config.yaml` under `skills.external_dirs` so autonomous skill curators cannot mutate or overwrite audited team workflows.
- **Six Remaining Hub Sources:** `official`, `hermes-index`, `well-known` (`/.well-known/skills/index.json`), direct `url`, `lobehub`, and `browse-sh`.

```bash
# Audit installed skills against the 350-repo revocation list
hermes skills check

# Remove any flagged or unvetted skill immediately
hermes skills uninstall <skill-name>

# Disable unattended daily plugin auto-updates on production/team hosts
hermes plugins auto-update off
```

## 3. Caffeinated Code `Hermes` vs. Official `Hermes Agent` (`v1.1.2`) & 30-Day Sentiment

On macOS and iOS, two distinct apps share the "Hermes" name. They are **not** interchangeable runtimes:

- **Official `Hermes Agent` (`v1.1.2`, Nous Research):** Full runtime, local gateway, Desktop app, Webapp, Nous Portal Cloud integration, and Official Hermes Mobile (App Store & Google Play, launched December 16, 2026).
- **Caffeinated Code `Hermes` (`Version 1.0`, build `2612271643`, `© 2026 Caffeinated Code`):** An independent, MIT-licensed native Swift/SwiftUI **frontend client** (`vburojevic/hermes`, `hermesapp.dev`) for iPhone, iPad, and Mac (OS 26+). It is **not affiliated with Nous Research** and does not manage Nous Portal organizations or Hermes Cloud agents.

| Dimension | Official `Hermes Agent` (`v1.1.2` + Mobile) | Caffeinated Code `Hermes` (`v1.0` SwiftUI) |
| :--- | :--- | :--- |
| **Role** | Complete agent runtime, gateway, Cloud hub, and cross-platform UI | Native Apple frontend client only (connects to a self-hosted Hermes API server) |
| **Distribution** | Official Desktop installer + App Store & Google Play | TestFlight public beta (iOS/iPadOS) + notarized Sparkle builds (macOS) |
| **Auth & Privacy** | Nous Portal OAuth (free for self-hosted) + optional Cloud sync | Zero account, zero telemetry, Apple Keychain-only credentials, QR pairing via URL fragment |
| **Backend Protocol** | Built-in Webapp gateway (`127.0.0.1:9120`) + Nous Cloud | Self-hosted `API_SERVER_ENABLED=true` (port `8642`) + `hermes serve` (Bot Mode) |
| **Apple-Native Extras** | Unified Desktop/Web/Mobile parity, Cloud agent management | Optional `hermes-app-push` (E2EE blind relay, Face ID Lock Screen approvals, Live Activities, Unicode anti-spoofing, blocks safety-flagged commands from notification approval) + `hermes-app-widgets` native SwiftUI cards |

### 30-Day Community Sentiment (`2026-11-28` to `2026-12-28`)

- **Mainstream Consolidation (`r/hermesagent`):** Top threads (`218`–`268` upvotes) around the December 16 Official Hermes Mobile launch and `v1.1.0`–`v1.1.2` Desktop releases coalesced around the official unified gateway—commonly summarized as *"no more third-party apps or `hermes serve` needed."*
- **Apple / Privacy-Purist Niche:** Users prioritizing native SwiftUI responsiveness, zero Nous Portal accounts, Keychain-only API keys, Lock Screen Face ID approvals, and native iOS widgets continue to pair a self-hosted Hermes backend with independent native clients—primarily Caffeinated Code `Hermes` alongside alternatives such as `Hermex`, `Hermes Conduit`, `HQ`, and `Moonstone`.

## 4. iPhone-to-MacBook Pro Remote Access over Tailscale

Both mobile clients can connect privately to a MacBook Pro running Hermes Agent over a Tailscale tailnet without exposing ports to the public internet.

```mermaid
flowchart LR
    iPhone["iPhone on Tailscale"] -->|"HTTPS via tailscale serve\n(Official Hermes Mobile)"| TS9120["MacBook Pro Tailnet\nhttps://mac.tailnet.ts.net -> 127.0.0.1:9120"]
    TS9120 --> GW["Hermes Desktop Gateway (v1.1.2)\nLocal Agents + Hermes Cloud Sync"]
    iPhone -->|"Static API_SERVER_KEY\n(Caffeinated Code TestFlight)"| TS8642["MacBook Pro Tailnet\n100.x.y.z:8642 (Tailscale IP only)"]
    TS8642 --> API["hermes serve (Bot Mode)\nAPI_SERVER_ENABLED=true"]
```

### Side-by-Side Tailscale Setup Comparison

| Setup Step | Official Hermes Mobile (Recommended Default) | Caffeinated Code `Hermes` (TestFlight) |
| :--- | :--- | :--- |
| **MacBook Pro Listener** | Keep Webapp bound to loopback `127.0.0.1:9120`. | Enable `API_SERVER_ENABLED=true` on port `8642`, bind `API_SERVER_HOST=<tailscale-100-ip>` (avoid `0.0.0.0` on public Wi-Fi), and run `hermes serve`. |
| **Tailscale Exposure** | Run `tailscale serve --bg 9120` to publish `https://<machine>.<tailnet>.ts.net` inside your tailnet. **Never use `tailscale funnel`** (which exposes the gateway to the public internet). | Reachable directly over the tailnet at `http://<tailscale-100-ip>:8642` (or via Tailscale HTTPS if fronted by Serve). |
| **Pairing & Auth** | Register the Tailscale URL in Desktop `Settings -> Machines -> Web access -> My own URL`, then sign in via Nous Portal OAuth on iPhone (free for self-hosted). | Generate a strong static `API_SERVER_KEY` (16+ characters) and pair via QR code (URL-fragment credentials) or manual `<tailscale-ip>:8642` entry. |
| **Mac Sleep Behavior** | Local Mac agents pause when the Mac sleeps, while **Hermes Cloud agents stay online in the same list**. | Local Mac agents pause when the Mac sleeps (no Hermes Cloud fallback). |
| **Best Fit** | MAEGA TEAM default: single app for local MacBook Pro + Hermes Cloud agents, zero extra daemon (`hermes serve` not required). | Apple-native / zero-account workflows needing Face ID Lock Screen approvals (`hermes-app-push`) and SwiftUI widgets (`hermes-app-widgets`). |

## 5. Source References

- [NousResearch/hermes-agent GitHub Releases](https://github.com/NousResearch/hermes-agent/releases)
- [Xerj — Hermes Agent v1.1 Release Analysis](https://xerj.org/science/hermes-agent-v1-1)
- [CorpusIQ — Hermes Agent v1.1.1 Changelog](https://www.corpusiq.io/docs/hermes/changelog/v1.1.1)
- [BetterClaw — Hermes Agent Latest Version Tracker](https://www.betterclaw.io/blog/hermes-agent-latest-version)
- [AgentUpdates — Hermes Agent Release Feed](https://agentupdates.info/agents/hermes-agent)
- [ClawMessenger — Hermes Agent v1.1.0 Upgrade Audit](https://www.clawmessenger.com/blog/hermes-agent-v1-1-0-upgrade-audit)
- [Nous Hermes Agent Docs — Skills](https://hermesagent.com/docs/user-guide/features/skills)
- [Dark Reading — Malicious OpenClaw Skills on ClawHub Threaten AI Supply Chain](https://www.darkreading.com/cyber-risk/malicious-openclaw-skills-clawhub-threaten-ai-supply-chain)
- [MIT AI Risk Repository — Incident 1368: Malicious OpenClaw Skills Delivered AMOS](https://airisk.mit.edu/ai-incidents/1368-malicious-openclaw-skills-reportedly-delivered-amos)
- [arXiv:2605.11418v1 — Semantic Evasion Against Agent Skill Scanners](https://arxiv.org/html/2605.11418v1)
- [Caffeinated Code Hermes App Official Site](https://hermesapp.dev/)
- [Caffeinated Code Hermes App Privacy Policy](https://hermesapp.dev/privacy)
- [vburojevic/hermes GitHub Repository](https://github.com/vburojevic/hermes)
- [vburojevic/hermes-app-widgets GitHub Repository](https://github.com/vburojevic/hermes-app-widgets)
- [Caffeinated Code Hermes Public TestFlight Beta](https://testflight.apple.com/join/CVhbq8Ur)
- [Moonstone — Third-Party Apps for Hermes Agent](https://moonstone.chat/blog/apps-for-hermes-agent)
- [Reddit r/hermesagent — Hermes Web App & Mobile App Unified Preview](https://www.reddit.com/r/hermesagent/comments/1ydipgs/hermes_web_app_mobile_app_preview_new_unified/)
- [Reddit r/hermesagent — Official Hermes Mobile App Launch First Look](https://www.reddit.com/r/hermesagent/comments/1ymdoog/the_official_hermes_mobile_app_is_here_first_look/)
- [Nous Hermes Agent Docs — Official Mobile App Guide](https://hermesagent.com/docs/user-guide/mobile)
- [Nous Hermes Agent Docs — Webapp Authentication & Remote Access](https://hermesagent.com/docs/user-guide/features/webapp-auth)

---

**Navigation:** [<- 5. DevOps & Hosting](./05-devops-and-hosting.md) | [Home (Index)](./index.md) | **6. Releases, Security & Clients** | [Standalone Web Viewer](./site.html) | [Version History](./version_history.md) | [404 Page](./404.md)

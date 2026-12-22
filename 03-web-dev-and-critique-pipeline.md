# Concern 3A: Web App Development & Critique-Heavy Agentic Coding

**Breadcrumb:** [Home (Index)](./index.md) > **3. Web Dev & Critique**
**Navigation:** [Home (Index)](./index.md) | [1. Budget](./01-budget-and-cost.md) | [2. Team Architecture](./02-team-architecture.md) | **3. Web Dev & Critique** | [4. Release Cybersecurity](./04-release-cybersecurity-audit.md) | [5. DevOps & Hosting](./05-devops-and-hosting.md) | [Standalone Web Viewer](./site.html)

*Version: `v1.0.0` | Updated: `2026-12-21 23:25:00 EST (America/Detroit)`*

The defining 2026 engineering standard for high-accuracy agentic web development is **strict maker-checker separation**: the agent that writes code **never grades it**, and every critic runs in a **fresh context window with read-only permissions** on a **different model family**. During daily development, minimal cycles are spent on cybersecurity; the team focuses 90%+ of review compute on **finding bugs, logic flaws, spec drift, and test-gaming**, deferring heavy cybersecurity adversarial audits to the **Staging release gate**.

## 1. Critique-Heavy Inner Development Loop Diagram

```mermaid
flowchart TD
    Spec["1. Spec + Locked Acceptance Criteria\n(AGENTS.md + Task Slice)"] --> Dev["2. Builder: dev Profile\nDeepSeek-V4.1-Flash-1214 (Read/Write)"]
    Dev -->|"2-Strike Bug or Complex Design"| Arch["3. Architect: architect Profile\nClaude Opus 5.6 high (Read/Write)"]
    Arch -->|"Patch Spec / Fix"| Dev
    Dev --> Test["4. Deterministic Test Checker\nTypecheck + Lint + Locked Vitest/Playwright"]
    Test -- "Fail" --> Dev
    Test -- "Green (Raw Output Verified)" --> Lanes["5. Fresh-Context Read-Only Critics (Cross-Family)"]
    subgraph Lanes["Specialized Critique Lanes (Read-Only, Different Model Family)"]
        L1["Lane A: Logic & Bug Critic\nGPT-6.1 Sol / GPT-6.3 Astra"]
        L2["Lane B: Breaker & Test-Gaming Auditor\nInspects Test Diffs First + Hostile Inputs"]
        L3["Lane C: UI / Visual QA\nPlaywright Screenshots + DeepSeek Vision"]
    end
    Lanes -- "P0 / P1 Findings (Max 2-3 Rounds)" --> Arch
    Lanes -- "P0/P1 Clean (P2/P3 Advisory)" --> Merge["6. Human PR Merge to Dev / Staging Branch"]
```

## 2. The Four Pillars of 2026 Critique-Heavy Agentic Coding

### Pillar 1: Strict Maker-Checker Separation ("Model Inversion")
- **Why Self-Review Fails:** Studies show LLMs systematically favor their own diffs—fixing identical bugs when shown as external code while approving them in self-review.
- **Model Inversion Advantage:** Greptile's production analysis (reviewing ~1% of GitHub PRs) found that **reviewing Claude-written code with GPT (and vice versa) catches ~10% more bugs**, and vendor evaluations report up to **~40% hallucination reduction** across mixed-family maker-checker passes.
- **Hard Boundary:** Give `critic` profiles **read-only tools only**—never let a critic edit files or weaken tests. Only `dev` and `architect` write code.

### Pillar 2: Split Critique into Specialized Lanes and Models
Monolithic "review everything in this PR" prompts suffer from attention dilution (SWE-PRBench showed dumping full repo context into one reviewer actually *lowered* recall to 15-31%). Split critique by **risk tier** (Cloudflare's 2026 production model across 131,246 review runs):
- **Trivial diffs (copy/CSS):** Deterministic lint/typecheck + 1 lightweight pass.
- **Standard feature PRs (3 Specialized Lanes):**
  1. **Lane A — Logic, State & Edge-Case Critic (`GPT-6.1 Sol` / `GPT-6.3 Astra`):** Checks concurrency, race conditions, null/boundary paths, API contract mismatches, and missing error handling against the spec.
  2. **Lane B — Breaker & Test-Gaming Auditor (`GPT-6.1 Sol`):** Inspects **test-file diffs first** (on *ImpossibleBench*, frontier models gamed contradictory tests ~54% of the time unless explicitly checked), then feeds hostile/edge inputs.
  3. **Lane C — UI & Visual QA (`Playwright MCP` + `DeepSeek-V4.1-Flash` Vision):** Compares rendered desktop/mobile screenshots against the approved blueprint to catch layout drift code critics never see.
- **Release-Candidate PRs (Staging Only):** Triggers **Lane D — Non-Gated Cybersecurity Adversarial Auditor** (see [Concern 3B](./04-release-cybersecurity-audit.md)).

### Pillar 3: Prompt Critics Without Losing Recall or Looping Forever
- **Gate ONLY P0/P1; Keep P2/P3 Advisory:** Blocking merges on style nits causes developers to ignore the bot (a July 2026 study of 31,073 CodeRabbit comments found **56.3% rejected** due to noise). Require explicit waivers only for `P0` (crash/data loss/broken auth) and `P1` (functional bug/spec violation).
- **Write an Explicit "What NOT to Flag" Section:** Ban formatting, naming preferences, speculative refactors, and lockfile/vendored-file comments.
- **Hard Loop & Commit Circuit Breakers:**
  - Cap Critic -> Architect fix loops at **2-3 rounds max**; if a P0/P1 survives Round 3, halt and escalate to the US Tech Lead.
  - Cancel stale reviews on force-push and pause automatic re-reviews after **5 commits** on the same PR.
- **Anti-Sycophancy Output Contract:** Require every finding to cite `file:line`, a concrete reproduction input, severity (`P0`-`P3`), and whether any test assertion was weakened.

### Pillar 4: Track Quality Metrics That Prevent Silent Decay
High agent throughput masks gradual architectural rot unless tracked weekly:

| Metric | Target Threshold | Why It Prevents Silent Decay |
| :--- | :--- | :--- |
| **Effective False-Positive Rate** | **< 10%** (Tricorder standard) | Above 10%, developers rubber-stamp or bypass critic gates |
| **Test-Gaming / Weakened Assertion Rate** | **0%** | Catches agents silently relaxing tests to make CI green |
| **First-Pass Critic Clean Rate** | **>= 70%** | Drops signal degrading prompts, bloated context, or missing `AGENTS.md` rules |
| **Loop Convergence Rate (<= 2 rounds)** | **>= 85%** | Detects oscillating maker-checker loops burning tokens |
| **Escaped Defect Rate (Prod/Staging)** | **Trending down** | Feeds real incident PRs back into a regression eval set (Greptile Fix #2) |
| **Token Cost per Merged PR** | **Tracked by profile** | Prevents silent drift from DeepSeek Flash into expensive Opus/Astra loops |

## 3. Complete Agent Role Roster & Ready-to-Use Hermes Configs

### A. Main Builder (`~/.hermes/config.yaml`)
```yaml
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

delegation:
  profile: architect
  inherit_mcp_toolsets: false
  toolsets: [file, terminal, web]

auxiliary:
  review:
    provider: anthropic
    model: claude-sonnet-5-6
  compression:
    provider: auto
    model: ""
  title_generation:
    provider: auto
    model: ""

compression:
  enabled: true
  threshold: 0.50
  threshold_tokens: 80000

skills:
  index_desc_limit: 60
```

### B. Dedicated Architect (`~/.hermes/profiles/architect/config.yaml`)
```yaml
model:
  provider: anthropic
  default: claude-opus-5-6

agent:
  reasoning_effort: high # Use /reasoning xhigh for brutal system/security redesigns

fallback_providers:
  - provider: anthropic
    model: claude-sonnet-5-6

auxiliary:
  compression:
    provider: anthropic
    model: claude-sonnet-5-6
  title_generation:
    provider: anthropic
    model: claude-haiku-5-5

compression:
  enabled: true
  threshold: 0.50
  threshold_tokens: 100000
```

### C. Read-Only Cross-Family Bug Critic (`~/.hermes/profiles/critic/config.yaml`)
```yaml
model:
  provider: openai
  default: gpt-6.1-sol

agent:
  reasoning_effort: medium

fallback_providers:
  - provider: openai
    model: gpt-6.3-astra

compression:
  enabled: true
  threshold: 0.50
  threshold_tokens: 80000
```

## 4. Curated 2026 YouTube Research Library (Critique & Agentic Engineering)

- [Daksh Gupta (Greptile) — How to Build an AI Code Review Agent (Model Inversion, Historical PR Datasets, Sandbox Testing)](https://www.youtube.com/watch?v=4UtrRVtUN_g)
- [Patrick Ellis — Anthropic's NEW Claude Code Review Agent (Inner vs. Outer Loop & Automated PR Reviews)](https://www.youtube.com/watch?v=nItsfXwujjg)
- [Zen van Riel — The Agentic Engineer Workflow You Need In 2026 (Parallel Effort Windows, Git Worktrees, Context Drift)](https://www.youtube.com/watch?v=ElYxdpYi4U0)
- [Owain Lewis — I Built an Agentic Software Factory with Codex and Claude Code (Worktrees, Triage, Automated Review)](https://www.youtube.com/watch?v=AbpyqAfxZ8c)

## Source References

- [Augment Code — Adversarial Code Review: Why the Maker Shouldn't Grade the Checker](https://www.augmentcode.com/guides/adversarial-code-review)
- [OrcaRouter — AI Code Review in 2026: What It Catches, Misses, and How to Gate It](https://www.orcarouter.ai/blog/ai-code-review)
- [MyZone AI — Agentic Development Best Practices (Adversarial Pair & Breaker Roles)](https://myzone.ai/pages/guides/agentic-development-101)
- [Karan Bansal — Loop Engineering & Stop Hooks](https://karanbansal.in/blog/loop-engineering/)
- [OCDevel — Agentic Coding Specs, ImpossibleBench Test-Gaming & Review](https://ocdevel.com/mlg/mla-24)

---

**Navigation:** [<- 2. Team Architecture](./02-team-architecture.md) | [Home (Index)](./index.md) | **3. Web Dev & Critique** | [Next: 4. Release Cybersecurity ->](./04-release-cybersecurity-audit.md) | [Standalone Web Viewer](./site.html) | [404 Page](./404.md)

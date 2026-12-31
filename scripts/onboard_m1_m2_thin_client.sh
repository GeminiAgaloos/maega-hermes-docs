#!/usr/bin/env bash
# MAEGA TEAM — macOS Apple Silicon Onboarding & Audit Script (Nous Hermes v1.1.2 Stable)
# Purpose: Configure older M1/M2 MacBook Airs (8 GB / 16 GB) as lightweight Cloud-first
#          thin clients for Nous Hermes Agent with zero local LLM weights, optional
#          Hostinger KVM 4 remote SSH build offloading via `hermes machines`, and
#          version-aware security/macOS audits (runnable on ANY MAEGA Mac via --audit-only).
# Usage:
#   bash onboard_m1_m2_thin_client.sh [--dry-run] [--audit-only] [--ssh-host HOST] [--ssh-user USER] [--machine-name NAME] [--force]

set -euo pipefail

DRY_RUN=0
AUDIT_ONLY=0
FORCE=0
SSH_HOST=""
SSH_USER="dev"
MACHINE_NAME="maega-kvm4-build"
HERMES_DIR="${HOME}/.hermes"
CONFIG_FILE="${HERMES_DIR}/config.yaml"
ENV_EXAMPLE="${HERMES_DIR}/.env.example"
ENV_FILE="${HERMES_DIR}/.env"
TARGET_STABLE="1.1.2"
RETIRE_TEMP_AUDITS_AT="1.2.0"

usage() {
  cat << 'EOF'
MAEGA TEAM — macOS Apple Silicon Thin-Client Onboarding & Audit (Hermes v1.1.2 Stable)

Options:
  --dry-run             Preview all checks and generated files without modifying ~/.hermes
  --audit-only          Run hardware, security, plugin, and macOS PTY audits only (safe on M4/M4 Pro too)
  --ssh-host HOST       Optional Hostinger KVM 4 hostname/IP to register via `hermes machines`
  --ssh-user USER       SSH username for remote build host (default: dev)
  --machine-name NAME   Friendly machine name in `hermes machines` (default: maega-kvm4-build)
  --force               Overwrite existing ~/.hermes/config.yaml (always creates a .bak copy first)
  -h, --help            Show this help message
EOF
}

version_ge() {
  # Returns 0 if $1 >= $2 (numeric dot-separated SemVer)
  [[ "$(printf '%s\n%s\n' "$2" "$1" | sort -V | head -n1)" == "$2" ]]
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --dry-run) DRY_RUN=1; shift ;;
    --audit-only) AUDIT_ONLY=1; shift ;;
    --force) FORCE=1; shift ;;
    --ssh-host) SSH_HOST="${2:-}"; shift 2 ;;
    --ssh-user) SSH_USER="${2:-}"; shift 2 ;;
    --machine-name) MACHINE_NAME="${2:-}"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage; exit 1 ;;
  esac
done

echo "=================================================================="
echo " MAEGA TEAM — macOS Hermes Onboarding & Security Audit (v1.5.0)"
echo " Target Runtime: Nous Hermes Agent v${TARGET_STABLE} Stable (Cloud-First)"
echo "=================================================================="

# Step 1: Hardware & Memory Preflight
OS_NAME="$(uname -s)"
CHIP_NAME="Unknown"
RAM_GB="Unknown"

if [[ "$OS_NAME" == "Darwin" ]]; then
  CHIP_NAME="$(sysctl -n machdep.cpu.brand_string 2>/dev/null || echo 'Apple Silicon')"
  RAM_BYTES="$(sysctl -n hw.memsize 2>/dev/null || echo 0)"
  if [[ "$RAM_BYTES" -gt 0 ]]; then
    RAM_GB="$(( RAM_BYTES / 1024 / 1024 / 1024 ))"
  fi
fi

echo "[1/6] Hardware Preflight"
echo "  OS   : ${OS_NAME}"
echo "  Chip : ${CHIP_NAME}"
echo "  RAM  : ${RAM_GB} GB"

if [[ "$RAM_GB" != "Unknown" && "$RAM_GB" -le 8 ]]; then
  echo "  NOTE : 8 GB unified memory detected -> enforcing STRICT thin-client mode."
  echo "         Zero local LLMs, zero local Docker Compose stacks, zero local Playwright."
fi

if pgrep -x "ollama" >/dev/null 2>&1; then
  echo "  WARN : Ollama is currently running locally! Stop Ollama to reclaim RAM on M1/M2 Air."
fi
if pgrep -f "Docker Desktop" >/dev/null 2>&1; then
  echo "  WARN : Docker Desktop is running locally! Offload container builds to Hostinger KVM 4 on M1/M2 Air."
fi

# Step 2: Hermes Agent Stable Version Detection
echo ""
echo "[2/6] Hermes Agent Installation & Version Check"
HERMES_RAW_VER="not-installed"
HERMES_SEMVER=""
if command -v hermes >/dev/null 2>&1; then
  HERMES_RAW_VER="$(hermes --version 2>/dev/null | head -n1 || echo 'unknown')"
  HERMES_SEMVER="$(printf '%s' "${HERMES_RAW_VER}" | grep -Eo '[0-9]+\.[0-9]+\.[0-9]+' | head -n1 || true)"
  echo "  CLI     : Found (${HERMES_RAW_VER})"
else
  echo "  CLI     : Not found in PATH."
  echo "            Install Hermes Desktop v${TARGET_STABLE} Stable (Apple Silicon DMG) from:"
  echo "            https://github.com/NousResearch/hermes-agent/releases"
fi

if [[ -d "/Applications/Hermes Agent.app" ]]; then
  echo "  Desktop : /Applications/Hermes Agent.app detected."
else
  echo "  Desktop : /Applications/Hermes Agent.app not detected (install Stable Apple Silicon DMG)."
fi

if [[ "$AUDIT_ONLY" -eq 0 ]]; then
  # Step 3: Write Thin-Client ~/.hermes/config.yaml
  echo ""
  echo "[3/6] Thin-Client Config Generation (${CONFIG_FILE})"

  CONFIG_PAYLOAD="$(cat << 'YAML'
# MAEGA TEAM — Tier A (M1/M2 MacBook Air) Thin-Client Hermes Config (v1.1.2 Stable)
# All heavy inference runs on remote APIs; heavy builds run on Hermes Cloud / Hostinger KVM SSH.
runtime:
  mode: thin-client
  local_models: disabled
  update_channel: stable
  background_updates: true

security:
  # [TEMP-AUDIT: v1.1.2 -> keep false until Stable >= v1.2.0 enforces left-core migration gate]
  allow_lazy_installs: false

model:
  default: deepseek/deepseek-v4.1-flash-1214
  provider_fallback: deepinfra/deepseek-v4.1-flash-1214

compression:
  enabled: true
  threshold_tokens: 80000

guardrails:
  block_local_ollama: true
  require_portal_spend_cap: true
  maker_checker_strict_separation: true

profiles:
  dev:
    description: "Daily full-stack web coding (75-80% of turns, remote DeepSeek V4.1-Flash)"
    model: deepseek/deepseek-v4.1-flash-1214
    permissions: read_write_dev
    compression_threshold_tokens: 80000

  architect:
    description: "Architecture design, 2-strike debugging, and Critic/Security fixes"
    model: anthropic/claude-opus-5.6
    reasoning_effort: high
    permissions: read_write_dev
    compression_threshold_tokens: 100000

  critic:
    description: "Fresh-context cross-family read-only bug & logic critic (max 2-3 loops)"
    model: openai/gpt-6.1-sol
    permissions: read_only
    max_loops: 3

  sec-auditor:
    description: "Release-gate Staging cybersecurity adversarial auditor (non-gated models)"
    model: xiaomi/mimo-v2.6-flash
    fallback_model: deepseek/deepseek-v4.1-flash-1214
    permissions: read_only
    release_gate_only: true
    max_loops: 2
YAML
)"

  if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "  [DRY-RUN] Would create ${HERMES_DIR} and write ${CONFIG_FILE}."
  else
    mkdir -p "${HERMES_DIR}"
    if [[ -f "${CONFIG_FILE}" ]]; then
      if [[ "$FORCE" -eq 1 ]]; then
        BACKUP_FILE="${CONFIG_FILE}.bak.$(date +%Y%m%d_%H%M%S)"
        cp "${CONFIG_FILE}" "${BACKUP_FILE}"
        echo "  Backed up existing config -> ${BACKUP_FILE}"
        printf '%s\n' "${CONFIG_PAYLOAD}" > "${CONFIG_FILE}"
        echo "  Wrote thin-client config  -> ${CONFIG_FILE}"
      else
        echo "  SKIP : ${CONFIG_FILE} already exists. Re-run with --force to replace (auto-backups first)."
      fi
    else
      printf '%s\n' "${CONFIG_PAYLOAD}" > "${CONFIG_FILE}"
      echo "  Wrote thin-client config  -> ${CONFIG_FILE}"
    fi
  fi

  # Step 4: Generate ~/.hermes/.env.example & Lock Permissions
  echo ""
  echo "[4/6] Secrets Hygiene (${ENV_EXAMPLE})"
  ENV_TEMPLATE="$(cat << 'ENV'
# MAEGA TEAM — Local BYOK / Nous Portal Secrets (NEVER commit to Git)
# Copy to ~/.hermes/.env and fill with your assigned keys:
#   cp ~/.hermes/.env.example ~/.hermes/.env && chmod 600 ~/.hermes/.env
NOUS_PORTAL_API_KEY=replace_me
DEEPSEEK_API_KEY=replace_me
DEEPINFRA_API_KEY=replace_me
ANTHROPIC_API_KEY=replace_me
OPENAI_API_KEY=replace_me
XIAOMI_MIMO_API_KEY=replace_me
ENV
)"

  if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "  [DRY-RUN] Would write ${ENV_EXAMPLE} and enforce chmod 600 on ${ENV_FILE} if present."
  else
    printf '%s\n' "${ENV_TEMPLATE}" > "${ENV_EXAMPLE}"
    echo "  Wrote secrets template    -> ${ENV_EXAMPLE}"
    if [[ -f "${ENV_FILE}" ]]; then
      chmod 600 "${ENV_FILE}"
      echo "  Verified chmod 600 on     -> ${ENV_FILE}"
    else
      echo "  NEXT : cp ~/.hermes/.env.example ~/.hermes/.env && chmod 600 ~/.hermes/.env"
    fi
  fi

  # Step 5: Optional Hostinger KVM 4 Remote SSH Machine Registration
  echo ""
  echo "[5/6] Remote SSH Build Offload (Hostinger KVM 4 via hermes machines)"
  if [[ -n "${SSH_HOST}" ]]; then
    if [[ "$DRY_RUN" -eq 1 ]]; then
      echo "  [DRY-RUN] Would run: hermes machines add ${MACHINE_NAME} --ssh ${SSH_USER}@${SSH_HOST}"
    elif command -v hermes >/dev/null 2>&1; then
      echo "  Registering remote SSH build machine '${MACHINE_NAME}' (${SSH_USER}@${SSH_HOST})..."
      hermes machines add "${MACHINE_NAME}" --ssh "${SSH_USER}@${SSH_HOST}" || \
        echo "  NOTE : Run 'hermes machines' interactively if your CLI version uses a guided prompt."
    else
      echo "  NOTE : Install Hermes CLI first, then run:"
      echo "         hermes machines add ${MACHINE_NAME} --ssh ${SSH_USER}@${SSH_HOST}"
    fi
  else
    echo "  No --ssh-host passed. When ready to offload Docker/Playwright/next build, run:"
    echo "    hermes machines add maega-kvm4-build --ssh dev@<your-hostinger-kvm4-ip>"
  fi
else
  echo ""
  echo "[3-5/6] Skipped config/secrets/SSH writes (--audit-only mode)."
fi

# Step 6: Version-Aware Security, Config & macOS PTY Audits
echo ""
echo "[6/6] Security, Plugin & macOS Workstation Audits"
TEMP_AUDITS_NEEDED=1
if [[ -n "${HERMES_SEMVER}" ]] && version_ge "${HERMES_SEMVER}" "${RETIRE_TEMP_AUDITS_AT}"; then
  TEMP_AUDITS_NEEDED=0
  echo "  INFO : Detected Hermes v${HERMES_SEMVER} (>= v${RETIRE_TEMP_AUDITS_AT})."
  echo "         Pre-v1.2.0 temporary audits below are ELIGIBLE FOR RETIREMENT via @rsi-governor."
fi

# 6A. [TEMP-AUDIT: v1.1.2 -> retire when Stable >= v1.2.0 (commit 32eb4766)]
if [[ -d "${HERMES_DIR}" ]]; then
  LAZY_MATCHES="$(grep -rnE 'allow_lazy_installs|user_allowed_commands' "${HERMES_DIR}" 2>/dev/null || true)"
  if [[ -n "${LAZY_MATCHES}" ]]; then
    echo "  [OK]   allow_lazy_installs / user_allowed_commands found:"
    printf '%s\n' "${LAZY_MATCHES}" | sed 's/^/           /'
  else
    echo "  [WARN] allow_lazy_installs / user_allowed_commands not explicitly set in ${HERMES_DIR}."
    echo "         Add 'security: { allow_lazy_installs: false }' to block unattended plugin migrations."
  fi

  # 6B. [TEMP-AUDIT: v1.1.2 -> retire when Stable >= v1.2.0 (commit a508770e)]
  STALE_KEY="$(grep -rn 'smart_model_routing' "${HERMES_DIR}" 2>/dev/null || true)"
  if [[ -n "${STALE_KEY}" ]]; then
    echo "  [WARN] Deprecated 'smart_model_routing' wizard key detected (removed in Dec 29 Canary a508770e):"
    printf '%s\n' "${STALE_KEY}" | sed 's/^/           /'
  else
    echo "  [OK]   Zero stale 'smart_model_routing' wizard keys in ${HERMES_DIR}."
  fi

  # 6C. [PERMANENT: v1.1.0+ skill supply-chain hygiene]
  LEGACY_REG="$(grep -rniE 'skills\.sh|clawhub' "${HERMES_DIR}" 2>/dev/null || true)"
  if [[ -n "${LEGACY_REG}" ]]; then
    echo "  [WARN] Dropped skill registry reference (skills.sh / ClawHub) detected:"
    printf '%s\n' "${LEGACY_REG}" | sed 's/^/           /'
    echo "         Replace with direct GitHub installs: hermes skills install owner/repo/path"
  else
    echo "  [OK]   Zero dropped skills.sh / ClawHub references in ${HERMES_DIR}."
  fi
else
  echo "  [INFO] ${HERMES_DIR} does not exist yet; skipping existing-config grep audits."
fi

# 6D. [TEMP-AUDIT: v1.1.2 -> update/retire when Stable >= v1.2.0 (commits 52aa6250 & 1304c8c7)]
if command -v hermes >/dev/null 2>&1; then
  PLUGIN_AUTO="$(hermes plugins auto-update status 2>/dev/null || echo 'unavailable')"
  echo "  [INFO] Plugin auto-update status: ${PLUGIN_AUTO}"
  if [[ "${TEMP_AUDITS_NEEDED}" -eq 1 ]]; then
    echo "  [WARN] On v1.1.2 Stable, do NOT install untrusted hosted plugins on profiles holding"
    echo "         Staging/Prod devops-bot tokens until v1.2.0 ships proxy/dashboard credential isolation."
  fi
fi

# 6E. [TEMP-AUDIT: v1.1.2 -> retire when Stable >= v1.2.0 (commit e6ec422c macOS PTY fix)]
if [[ "$OS_NAME" == "Darwin" ]]; then
  PTY_MAX="$(sysctl -n kern.tty.ptmx_max 2>/dev/null || echo 0)"
  PTY_USED="$(ls /dev/ttys* 2>/dev/null | wc -l | tr -d ' ')"
  if [[ "$PTY_MAX" -gt 0 ]]; then
    PTY_PCT="$(( PTY_USED * 100 / PTY_MAX ))"
    echo "  [INFO] macOS PTY usage: ${PTY_USED} / ${PTY_MAX} (${PTY_PCT}%)"
    if [[ "${TEMP_AUDITS_NEEDED}" -eq 1 && "$PTY_PCT" -ge 60 ]]; then
      echo "  [WARN] High macOS PTY usage on v1.1.2 Stable! Close idle Hermes terminals or test Canary"
      echo "         (macOS PTY leak fix e6ec422c ships in v1.2.0 Stable)."
    fi
  fi
fi

echo ""
echo "=================================================================="
echo " Post-Script Hermes Desktop v${TARGET_STABLE} Checklist (5 Quick Steps)"
echo "=================================================================="
echo "  1. Open Hermes Agent Desktop -> Settings -> About & Updates:"
echo "     Confirm Version = v${TARGET_STABLE}, Update channel = Stable, Background updates = ON."
echo "  2. Sign in to Nous Portal org 'MAEGA TEAM' (Group: web-devs)."
echo "  3. Confirm with US Lead that your monthly spend cap is raised from \$5 to \$20-\$30."
echo "  4. Use 'Copy Agent to Cloud' so daily execution runs on a scale-to-zero Cloud agent."
echo "  5. Join Shared Projects & install team skills via 'hermes skills install owner/repo/path'."
echo "=================================================================="

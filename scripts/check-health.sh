#!/usr/bin/env bash
# Health check & drift detector for Orca Bot setup and required/optional CLI tools.

set -uo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TEMPLATE_BOT_DIR="$REPO_ROOT/templates/orca/bot"
BOT_DIR_NAME="bot"
BOT_NAME=""

usage() {
  cat <<'EOF'
Usage: check-health.sh [--bot-dir <name>] [--bot-name <name>]

Options:
  --bot-dir <name>   Bot folder under ~/.orca/bots/ (default: bot)
  --bot-name <name>  Bot display name for 'orca bot tools' check (default: Bot)
  -h, --help         Show this help message
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    --bot-dir)
      [ $# -ge 2 ] || { echo "Error: --bot-dir requires a value" >&2; exit 1; }
      BOT_DIR_NAME="$2"
      shift 2
      ;;
    --bot-name)
      [ $# -ge 2 ] || { echo "Error: --bot-name requires a value" >&2; exit 1; }
      BOT_NAME="$2"
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
done

BOT_NAME="${BOT_NAME:-Bot}"

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
BOLD='\033[1m'
NC='\033[0m'

TOTAL_CHECKS=0
PASSED_CHECKS=0

pass() { echo -e "  [${GREEN}PASS${NC}] $1"; }
fail() { echo -e "  [${RED}FAIL${NC}] $1"; }
warn() { echo -e "  [${YELLOW}WARN${NC}] $1"; }
info() { echo -e "  [${BLUE}INFO${NC}] $1"; }

check_cmd() {
  local name="$1"
  local cmd="$2"
  ((TOTAL_CHECKS++))
  if command -v "$cmd" >/dev/null 2>&1; then
    local version
    version=$("$cmd" --version 2>&1 | head -n 1 || echo "ready")
    pass "$name ($cmd): $version"
    ((PASSED_CHECKS++))
  else
    fail "$name ('$cmd' not found in PATH)"
  fi
}

check_file() {
  local desc="$1"
  local file="$2"
  ((TOTAL_CHECKS++))
  if [ -f "$file" ]; then
    pass "$desc: $file"
    ((PASSED_CHECKS++))
  else
    fail "$desc: missing $file"
  fi
}

BOT_DIR="$HOME/.orca/bots/$BOT_DIR_NAME"

echo -e "\n${BOLD}${BLUE}======================================================${NC}"
echo -e "${BOLD}${BLUE}   ORCA BOT HEALTH CHECK (~/.orca/bots/$BOT_DIR_NAME)   ${NC}"
echo -e "${BOLD}${BLUE}======================================================${NC}\n"

echo -e "${BOLD}1. Required CLI Tools:${NC}"
check_cmd "Orca CLI" "orca"
check_cmd "GitHub CLI" "gh"
if command -v gh >/dev/null 2>&1; then
  if gh auth status >/dev/null 2>&1; then
    info "GitHub CLI authenticated ('gh auth status' ok)"
  else
    warn "GitHub CLI is not authenticated (run: gh auth login)"
  fi
fi

echo -e "\n${BOLD}2. Orca Bot Files ($BOT_DIR):${NC}"
check_file "Persona (SOUL.md)" "$BOT_DIR/SOUL.md"
check_file "Memory Index (MEMORY.md)" "$BOT_DIR/MEMORY.md"
check_file "Personal Overrides (local-overrides.md)" "$BOT_DIR/memory/local-overrides.md"
check_file "3-Tier SOP (orchestration-automation.md)" "$BOT_DIR/memory/orchestration-automation.md"
check_file "Rule: Context7 (context7.md)" "$BOT_DIR/memory/rules/context7.md"
check_file "Rule: API Naming (api-endpoint-naming.md)" "$BOT_DIR/memory/rules/api-endpoint-naming.md"
check_file "Rule: Spec-to-Backlog (spec-to-backlog.md)" "$BOT_DIR/memory/rules/spec-to-backlog.md"
check_file "Rule: Debugging & Recovery (debugging-and-recovery.md)" "$BOT_DIR/memory/rules/debugging-and-recovery.md"
check_file "Template: Worker Spec (worker-spec.md)" "$BOT_DIR/memory/templates/worker-spec.md"
check_file "PR Skill (SKILL.md)" "$BOT_DIR/skills/pr-auto-orchestration/SKILL.md"

echo -e "\n${BOLD}3. Template Sync (Drift Check):${NC}"
SYNCED_FILES=(
  "SOUL.md"
  "memory/orchestration-automation.md"
  "memory/rules/context7.md"
  "memory/rules/api-endpoint-naming.md"
  "memory/rules/spec-to-backlog.md"
  "memory/rules/debugging-and-recovery.md"
  "memory/templates/worker-spec.md"
  "skills/pr-auto-orchestration/SKILL.md"
)
DRIFT_LIST=()
for rel in "${SYNCED_FILES[@]}"; do
  if [ -f "$TEMPLATE_BOT_DIR/$rel" ] && [ -f "$BOT_DIR/$rel" ]; then
    if ! cmp -s "$TEMPLATE_BOT_DIR/$rel" "$BOT_DIR/$rel"; then
      DRIFT_LIST+=("$rel")
    fi
  elif [ -f "$TEMPLATE_BOT_DIR/$rel" ]; then
    DRIFT_LIST+=("$rel (missing)")
  fi
done
# Compare managed block inside MEMORY.md
if [ -f "$TEMPLATE_BOT_DIR/MEMORY.md" ] && [ -f "$BOT_DIR/MEMORY.md" ]; then
  TPL_BLOCK="$(awk '/<!-- orca-bot-template:start -->/{f=1} f{print} /<!-- orca-bot-template:end -->/{f=0}' "$TEMPLATE_BOT_DIR/MEMORY.md")"
  BOT_BLOCK="$(awk '/<!-- orca-bot-template:start -->/{f=1} f{print} /<!-- orca-bot-template:end -->/{f=0}' "$BOT_DIR/MEMORY.md")"
  if [ "$TPL_BLOCK" != "$BOT_BLOCK" ]; then
    DRIFT_LIST+=("MEMORY.md (managed block)")
  fi
fi

((TOTAL_CHECKS++))
if [ "${#DRIFT_LIST[@]}" -eq 0 ]; then
  pass "Bot files match repository template (0 drift; local-overrides & personal MEMORY facts excluded)"
  ((PASSED_CHECKS++))
else
  warn "Drift detected in: ${DRIFT_LIST[*]} (run: bash scripts/install-bot.sh --bot-dir $BOT_DIR_NAME --backup)"
fi

echo -e "\n${BOLD}4. Orca Runtime, Skills & Tools:${NC}"
((TOTAL_CHECKS++))
if command -v orca >/dev/null 2>&1 && orca bot list >/dev/null 2>&1; then
  pass "Orca runtime reachable ('orca bot list' succeeded)"
  ((PASSED_CHECKS++))
else
  warn "Orca runtime not reachable or 'orca bot list' failed (start Orca App to verify)."
fi

if command -v orca >/dev/null 2>&1; then
  INSTALLED_SKILLS="$(orca skills installed 2>/dev/null || true)"
  for skill in orca-cli orchestration; do
    ((TOTAL_CHECKS++))
    if printf '%s\n' "$INSTALLED_SKILLS" | grep -q "^$skill "; then
      pass "Bundled Orca skill installed: $skill"
      ((PASSED_CHECKS++))
    else
      warn "Bundled Orca skill missing: $skill (run: orca skills install --skill $skill)"
    fi
  done

  TOOLS_OUT="$(orca bot tools --bot "$BOT_NAME" 2>/dev/null | head -n 1 || true)"
  if [ -n "$TOOLS_OUT" ]; then
    info "Bot tools ($BOT_NAME): $TOOLS_OUT"
  fi
fi

echo -e "\n${BOLD}5. Optional Workflow Tools:${NC}"
if command -v backlog >/dev/null 2>&1; then
  BL_VER="$(backlog --version 2>&1 | head -n 1 || echo "ready")"
  pass "Backlog.md CLI (backlog): $BL_VER"
else
  info "Backlog.md CLI (backlog) not installed (optional; npm install -g backlog.md)"
fi

if command -v ocr >/dev/null 2>&1; then
  OCR_VER="$(ocr --version 2>&1 | head -n 1 || echo "ready")"
  pass "Open Code Review CLI (ocr): $OCR_VER"
else
  info "Open Code Review CLI (ocr) not installed (optional; npm install -g @alibaba-group/open-code-review)"
fi

echo -e "\n${BOLD}======================================================${NC}"
if [ "$PASSED_CHECKS" -eq "$TOTAL_CHECKS" ]; then
  echo -e "${GREEN}${BOLD}RESULT: $PASSED_CHECKS/$TOTAL_CHECKS checks passed.${NC}"
else
  echo -e "${YELLOW}${BOLD}RESULT: $PASSED_CHECKS/$TOTAL_CHECKS checks passed.${NC}"
  echo -e "Review [FAIL] or [WARN] items above."
fi
echo -e "${BOLD}======================================================${NC}\n"

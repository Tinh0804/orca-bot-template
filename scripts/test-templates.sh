#!/usr/bin/env bash
# Offline automated test suite for scripts and templates in orca-bot-template.

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP_ROOT="$(mktemp -d)"
trap 'rm -rf "$TMP_ROOT"' EXIT

fail() {
  printf '[FAIL] %s\n' "$1" >&2
  exit 1
}

pass() {
  printf '[PASS] %s\n' "$1"
}

# 1. Shell syntax checks
for script in "$REPO_ROOT"/scripts/*.sh; do
  bash -n "$script" || fail "bash -n failed for $script"
done
pass "Shell syntax check (bash -n) passed for all scripts"

if command -v shellcheck >/dev/null 2>&1; then
  shellcheck "$REPO_ROOT"/scripts/*.sh || fail "shellcheck failed"
  pass "shellcheck passed for all scripts"
fi

# 2. Fresh install-bot.sh into isolated HOME
FAKE_HOME="$TMP_ROOT/home"
mkdir -p "$FAKE_HOME/.orca/bots/bot"
HOME="$FAKE_HOME" bash "$REPO_ROOT/scripts/install-bot.sh" --bot-dir bot >/dev/null
for rel in \
  "SOUL.md" \
  "MEMORY.md" \
  "memory/local-overrides.md" \
  "memory/orchestration-automation.md" \
  "memory/rules/context7.md" \
  "memory/rules/api-endpoint-naming.md" \
  "memory/rules/spec-to-backlog.md" \
  "memory/rules/debugging-and-recovery.md" \
  "memory/templates/worker-spec.md" \
  "skills/pr-auto-orchestration/SKILL.md"; do
  [ -f "$FAKE_HOME/.orca/bots/bot/$rel" ] || fail "install-bot.sh missing $rel"
done
pass "install-bot.sh fresh install created all expected bot files"

# 3. Upgrade-safety test: preserve dated MEMORY facts & local-overrides.md
printf '\n- Custom override line\n' >> "$FAKE_HOME/.orca/bots/bot/memory/local-overrides.md"
cat <<'EOF' > "$FAKE_HOME/.orca/bots/bot/MEMORY.md"
# Memory
- 2026-12-06 Custom dated project fact that MUST survive upgrade.

- Quy trình điều phối 3 tầng (old baseline line)
- Bảo mật bộ nhớ: old line

One line per fact, newest first. Longer notes go in memory/<topic>.md.
EOF

HOME="$FAKE_HOME" bash "$REPO_ROOT/scripts/install-bot.sh" --bot-dir bot --backup >/dev/null
grep -Fq "2026-12-06 Custom dated project fact that MUST survive upgrade." "$FAKE_HOME/.orca/bots/bot/MEMORY.md" \
  || fail "Legacy MEMORY.md migration dropped custom dated fact"
grep -Fq "<!-- orca-bot-template:start -->" "$FAKE_HOME/.orca/bots/bot/MEMORY.md" \
  || fail "Legacy MEMORY.md migration did not insert start marker"
grep -Fq "Custom override line" "$FAKE_HOME/.orca/bots/bot/memory/local-overrides.md" \
  || fail "install-bot.sh overwrote local-overrides.md"

# Second upgrade (marked MEMORY.md)
HOME="$FAKE_HOME" bash "$REPO_ROOT/scripts/install-bot.sh" --bot-dir bot >/dev/null
grep -Fq "2026-12-06 Custom dated project fact that MUST survive upgrade." "$FAKE_HOME/.orca/bots/bot/MEMORY.md" \
  || fail "Marked MEMORY.md upgrade dropped custom dated fact"
[ "$(grep -c '<!-- orca-bot-template:start -->' "$FAKE_HOME/.orca/bots/bot/MEMORY.md")" -eq 1 ] \
  || fail "Duplicate template markers found in MEMORY.md"
pass "install-bot.sh upgrade preserved custom MEMORY facts and local-overrides.md"

# 4. Test init-project.sh
FAKE_PROJ="$TMP_ROOT/demo-project"
mkdir -p "$FAKE_PROJ"
bash "$REPO_ROOT/scripts/init-project.sh" "$FAKE_PROJ" --name "Demo Project" --with-claude-link >/dev/null
for rel in \
  "AGENTS.md" \
  "CLAUDE.md" \
  ".agent/memory/preferences.md" \
  ".agent/memory/decisions.md" \
  ".agent/instructions/working-method.md" \
  ".agent/instructions/architecture.md" \
  ".agent/instructions/runbook.md" \
  ".agent/instructions/security.md"; do
  [ -f "$FAKE_PROJ/$rel" ] || fail "init-project.sh missing $rel"
done
if grep -rn '\[PROJECT_NAME\]' "$FAKE_PROJ" >/dev/null; then
  fail "Unreplaced [PROJECT_NAME] placeholder left in scaffolded project"
fi
grep -Fq "Demo Project" "$FAKE_PROJ/AGENTS.md" || fail "Project name not substituted in AGENTS.md"
pass "init-project.sh scaffolded and rendered all project files"

# 5. Test setup-automation.sh --dry-run for all 3 presets
for preset in pr-auto-review ci-failure-triage; do
  OUT="$(bash "$REPO_ROOT/scripts/setup-automation.sh" --preset "$preset" --bot Bot --repo owner/demo --dry-run)"
  printf '%s' "$OUT" | grep -Fq -- "--runs-in" || fail "$preset dry-run missing --runs-in"
done
DIGEST_OUT="$(bash "$REPO_ROOT/scripts/setup-automation.sh" --preset daily-backlog-digest --bot Bot --repo owner/demo --workspace "$FAKE_PROJ" --dry-run)"
printf '%s' "$DIGEST_OUT" | grep -Fq -- "--precheck" || fail "daily-backlog-digest dry-run missing --precheck"
printf '%s' "$DIGEST_OUT" | grep -Eq '(\|\||\\\|\\\|)' || fail "daily-backlog-digest precheck missing || separator"
pass "setup-automation.sh dry-run passed for all 3 presets"

# 6. Check for deprecated CLI flags in templates & docs
if grep -rnE -- '--chat new|orca bot new-chat' "$REPO_ROOT/templates" "$REPO_ROOT/docs" "$REPO_ROOT/README.md" >/dev/null; then
  fail "Deprecated Orca CLI flags (--chat new / orca bot new-chat) found in templates or docs"
fi
pass "No deprecated Orca CLI flags found"

# 7. Check for accidental secrets or hardcoded local home paths in templates/docs
if grep -rnE '/Users/[A-Za-z0-9._-]+/|/home/[A-Za-z0-9._-]+/|gh[po]_[A-Za-z0-9]{20,}|AKIA[0-9A-Z]{16}' \
  "$REPO_ROOT/README.md" "$REPO_ROOT/docs" "$REPO_ROOT/templates" >/dev/null; then
  fail "Hardcoded local home path or credential pattern found in templates/docs"
fi
pass "Secret & hardcoded path scan clean"

printf '\nALL TEMPLATE TESTS PASSED.\n'

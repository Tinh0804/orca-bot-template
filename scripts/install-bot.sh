#!/usr/bin/env bash
# Install or safely upgrade Orca Bot configuration in ~/.orca/bots/<bot-dir>
# without modifying ~/.gemini/ or overwriting personal overrides/dated MEMORY facts.

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC_DIR="$REPO_ROOT/templates/orca/bot"

BOT_DIR_NAME="bot"
BOT_NAME=""
DO_BACKUP=false
WITH_SKILLS=false
CONFIGURE_BOT=false
CODE_WORK=""
QUESTIONS_MODE=""
DRY_RUN=false

usage() {
  cat <<'EOF'
Usage: install-bot.sh [options]

Options:
  --bot-dir <name>        Target folder name under ~/.orca/bots/ (default: bot)
  --bot-name <name>       Orca bot display name for --configure-bot (default: Bot)
  --backup                Back up existing bot files before updating
  --with-skills           Install bundled Orca skills (orca-cli, orchestration)
  --configure-bot         Apply optional 'orca bot set' flags (--code-work / --questions)
  --code-work <mode>      With --configure-bot: self | workers | default
  --questions <mode>      With --configure-bot: chat | needs-you | default
  --dry-run               Print planned operations without writing files
  -h, --help              Show this help message
EOF
}

log_info() { printf '[INFO] %s\n' "$1"; }
log_ok()   { printf '[OK]   %s\n' "$1"; }
log_warn() { printf '[WARN] %s\n' "$1"; }
log_skip() { printf '[SKIP] %s\n' "$1"; }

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
    --backup)
      DO_BACKUP=true
      shift
      ;;
    --with-skills)
      WITH_SKILLS=true
      shift
      ;;
    --configure-bot)
      CONFIGURE_BOT=true
      shift
      ;;
    --code-work)
      [ $# -ge 2 ] || { echo "Error: --code-work requires a value" >&2; exit 1; }
      CODE_WORK="$2"
      CONFIGURE_BOT=true
      shift 2
      ;;
    --questions)
      [ $# -ge 2 ] || { echo "Error: --questions requires a value" >&2; exit 1; }
      QUESTIONS_MODE="$2"
      CONFIGURE_BOT=true
      shift 2
      ;;
    --dry-run)
      DRY_RUN=true
      shift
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

case "$BOT_DIR_NAME" in
  ""|*/*|*..*)
    echo "Error: invalid --bot-dir name '$BOT_DIR_NAME'" >&2
    exit 1
    ;;
esac

if [ -n "$CODE_WORK" ]; then
  case "$CODE_WORK" in
    self|workers|default) ;;
    *) echo "Error: invalid --code-work '$CODE_WORK' (expected self|workers|default)" >&2; exit 1 ;;
  esac
fi

if [ -n "$QUESTIONS_MODE" ]; then
  case "$QUESTIONS_MODE" in
    chat|needs-you|default) ;;
    *) echo "Error: invalid --questions '$QUESTIONS_MODE' (expected chat|needs-you|default)" >&2; exit 1 ;;
  esac
fi

TARGET_DIR="$HOME/.orca/bots/$BOT_DIR_NAME"
JOURNAL_FILE="$TARGET_DIR/memory/journal/$(date +'%Y-%m').md"
BOT_NAME="${BOT_NAME:-Bot}"

copy_file() {
  local src="$1"
  local dst="$2"
  if [ "$DRY_RUN" = true ]; then
    log_info "[dry-run] copy $src -> $dst"
    return
  fi
  mkdir -p "$(dirname "$dst")"
  cp "$src" "$dst"
}

copy_if_missing() {
  local src="$1"
  local dst="$2"
  if [ -e "$dst" ]; then
    log_skip "Preserved existing personal file: $dst"
    return
  fi
  if [ "$DRY_RUN" = true ]; then
    log_info "[dry-run] create personal overrides file $dst"
    return
  fi
  mkdir -p "$(dirname "$dst")"
  cp "$src" "$dst"
  log_ok "Created personal overrides file: $dst"
}

merge_memory_file() {
  local src="$1"
  local dst="$2"
  local start_marker="<!-- orca-bot-template:start -->"
  local end_marker="<!-- orca-bot-template:end -->"

  if [ ! -f "$dst" ]; then
    copy_file "$src" "$dst"
    return
  fi

  if [ "$DRY_RUN" = true ]; then
    if grep -Fq "$start_marker" "$dst" && grep -Fq "$end_marker" "$dst"; then
      log_info "[dry-run] update managed template block in $dst (preserving personal facts)"
    else
      log_info "[dry-run] migrate legacy $dst -> managed block (preserving dated/custom facts)"
    fi
    return
  fi

  local tmp_block tmp_out
  tmp_block="$(mktemp)"
  tmp_out="$(mktemp)"
  trap 'rm -f "${tmp_block:-}" "${tmp_out:-}"' RETURN

  # Extract managed block (including markers) from template MEMORY.md
  awk -v s="$start_marker" -v e="$end_marker" '
    $0 == s { in_block = 1 }
    in_block { print }
    $0 == e { in_block = 0 }
  ' "$src" > "$tmp_block"

  if grep -Fq "$start_marker" "$dst" && grep -Fq "$end_marker" "$dst"; then
    # Replace only the managed block, keeping everything outside untouched.
    awk -v s="$start_marker" -v e="$end_marker" -v bf="$tmp_block" '
      $0 == s {
        while ((getline line < bf) > 0) print line
        close(bf)
        skipping = 1
        next
      }
      $0 == e {
        skipping = 0
        next
      }
      !skipping { print }
    ' "$dst" > "$tmp_out"
  else
    # Legacy MEMORY.md without markers: preserve header and custom/dated lines, replace old baseline bullets.
    awk -v bf="$tmp_block" '
      BEGIN {
        print "# Memory"
        print ""
      }
      /^# Memory$/ { next }
      /^[[:space:]]*$/ { next }
      /^One line per fact, newest first\./ { next }
      /^- Quy trình điều phối 3 tầng/ { next }
      /^- Tham chiếu quy chuẩn dự án:/ { next }
      /^- Tham chiếu quy chuẩn có điều kiện trong phạm vi Bot/ { next }
      /^- Chuẩn Review & PR/ { next }
      /^- Cổng PR & Circuit Breaker/ { next }
      /^- Kiểm tra tài khoản GitHub/ { next }
      /^- Tối ưu quota & tài nguyên:/ { next }
      /^- Bảo mật bộ nhớ:/ { next }
      { custom[++n] = $0 }
      END {
        for (i = 1; i <= n; i++) print custom[i]
        if (n > 0) print ""
        while ((getline line < bf) > 0) print line
        close(bf)
        print ""
        print "One line per fact, newest first. Longer notes go in memory/<topic>.md."
      }
    ' "$dst" > "$tmp_out"
  fi

  mv "$tmp_out" "$dst"
  rm -f "$tmp_block"
  trap - RETURN
  log_ok "Updated managed rules in $dst (preserved custom/dated facts)"
}

if [ ! -d "$TARGET_DIR" ]; then
  log_warn "Bot folder '$TARGET_DIR' does not exist yet."
  log_warn "Create the bot in Orca first so Orca registers bot.json, or this script will only create config files."
fi

if [ "$DO_BACKUP" = true ] && [ -d "$TARGET_DIR" ]; then
  BACKUP_DIR="$TARGET_DIR/.backup-$(date +'%Y%m%d-%H%M%S')"
  if [ "$DRY_RUN" = true ]; then
    log_info "[dry-run] backup existing SOUL.md, MEMORY.md, memory/, skills/ -> $BACKUP_DIR"
  else
    mkdir -p "$BACKUP_DIR"
    for item in SOUL.md MEMORY.md memory skills; do
      if [ -e "$TARGET_DIR/$item" ]; then
        cp -R "$TARGET_DIR/$item" "$BACKUP_DIR/$item"
      fi
    done
    log_ok "Backup saved to $BACKUP_DIR"
  fi
fi

# Note: never overwrite Orca-managed bot.json, AGENTS.md, or CLAUDE.md.
copy_file "$SRC_DIR/SOUL.md" "$TARGET_DIR/SOUL.md"
merge_memory_file "$SRC_DIR/MEMORY.md" "$TARGET_DIR/MEMORY.md"
copy_if_missing "$SRC_DIR/memory/local-overrides.md" "$TARGET_DIR/memory/local-overrides.md"
copy_file "$SRC_DIR/memory/orchestration-automation.md" "$TARGET_DIR/memory/orchestration-automation.md"
copy_file "$SRC_DIR/memory/rules/context7.md" "$TARGET_DIR/memory/rules/context7.md"
copy_file "$SRC_DIR/memory/rules/api-endpoint-naming.md" "$TARGET_DIR/memory/rules/api-endpoint-naming.md"
copy_file "$SRC_DIR/memory/rules/spec-to-backlog.md" "$TARGET_DIR/memory/rules/spec-to-backlog.md"
copy_file "$SRC_DIR/memory/rules/debugging-and-recovery.md" "$TARGET_DIR/memory/rules/debugging-and-recovery.md"
copy_file "$SRC_DIR/memory/templates/worker-spec.md" "$TARGET_DIR/memory/templates/worker-spec.md"
copy_file "$SRC_DIR/skills/pr-auto-orchestration/SKILL.md" "$TARGET_DIR/skills/pr-auto-orchestration/SKILL.md"

if [ "$DRY_RUN" = true ]; then
  log_info "[dry-run] ensure journal exists: $JOURNAL_FILE"
else
  mkdir -p "$(dirname "$JOURNAL_FILE")"
  touch "$JOURNAL_FILE"
  log_ok "Installed Orca Bot config into $TARGET_DIR"
fi

if [ "$WITH_SKILLS" = true ]; then
  if command -v orca >/dev/null 2>&1; then
    if [ "$DRY_RUN" = true ]; then
      orca skills install --skill orca-cli --skill orchestration --dry-run
    else
      orca skills install --skill orca-cli --skill orchestration
      log_ok "Installed bundled Orca skills (orca-cli, orchestration)"
    fi
  else
    log_warn "'orca' CLI not found in PATH; skipped installing bundled skills."
  fi
fi

if [ "$CONFIGURE_BOT" = true ]; then
  SET_CMD=(orca bot set --bot "$BOT_NAME")
  [ -n "$CODE_WORK" ] && SET_CMD+=(--code-work "$CODE_WORK")
  [ -n "$QUESTIONS_MODE" ] && SET_CMD+=(--questions "$QUESTIONS_MODE")
  if [ "${#SET_CMD[@]}" -eq 4 ]; then
    SET_CMD+=(--code-work workers --questions needs-you)
  fi
  if [ "$DRY_RUN" = true ]; then
    log_info "[dry-run] ${SET_CMD[*]}"
  elif command -v orca >/dev/null 2>&1; then
    "${SET_CMD[@]}"
    log_ok "Configured Orca bot settings via 'orca bot set'"
  else
    log_warn "'orca' CLI not found in PATH; skipped 'orca bot set'."
  fi
fi

log_info "Next: run 'bash $REPO_ROOT/scripts/check-health.sh --bot-dir $BOT_DIR_NAME'"

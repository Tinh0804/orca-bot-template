#!/usr/bin/env bash
# Install Orca Bot configuration into ~/.orca/bots/<bot-dir> without modifying ~/.gemini/.

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC_DIR="$REPO_ROOT/templates/orca/bot"

BOT_DIR_NAME="bot"
DO_BACKUP=false
WITH_SKILLS=false
DRY_RUN=false

usage() {
  cat <<'EOF'
Usage: install-bot.sh [options]

Options:
  --bot-dir <name>   Target folder name under ~/.orca/bots/ (default: bot)
  --backup           Back up existing bot files before overwriting
  --with-skills      Install bundled Orca skills (orca-cli, orchestration)
  --dry-run          Print planned operations without writing files
  -h, --help         Show this help message
EOF
}

log_info() { printf '[INFO] %s\n' "$1"; }
log_ok()   { printf '[OK]   %s\n' "$1"; }
log_warn() { printf '[WARN] %s\n' "$1"; }

while [ $# -gt 0 ]; do
  case "$1" in
    --bot-dir)
      [ $# -ge 2 ] || { echo "Error: --bot-dir requires a value" >&2; exit 1; }
      BOT_DIR_NAME="$2"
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

TARGET_DIR="$HOME/.orca/bots/$BOT_DIR_NAME"
JOURNAL_FILE="$TARGET_DIR/memory/journal/$(date +'%Y-%m').md"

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
copy_file "$SRC_DIR/MEMORY.md" "$TARGET_DIR/MEMORY.md"
copy_file "$SRC_DIR/memory/orchestration-automation.md" "$TARGET_DIR/memory/orchestration-automation.md"
copy_file "$SRC_DIR/memory/rules/context7.md" "$TARGET_DIR/memory/rules/context7.md"
copy_file "$SRC_DIR/memory/rules/api-endpoint-naming.md" "$TARGET_DIR/memory/rules/api-endpoint-naming.md"
copy_file "$SRC_DIR/memory/rules/spec-to-backlog.md" "$TARGET_DIR/memory/rules/spec-to-backlog.md"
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

log_info "Next: run 'bash $REPO_ROOT/scripts/check-health.sh --bot-dir $BOT_DIR_NAME'"

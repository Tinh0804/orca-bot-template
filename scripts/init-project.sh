#!/usr/bin/env bash
# Scaffold framework-agnostic AGENTS.md and .agent/ into a target repository.

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TEMPLATE_DIR="$REPO_ROOT/templates/project"

TARGET_REPO=""
PROJECT_NAME=""
WITH_CLAUDE_LINK=false
FORCE=false
DRY_RUN=false

usage() {
  cat <<'EOF'
Usage: init-project.sh <target-repo-path> [options]

Options:
  --name <project-name>  Project display name (default: directory basename)
  --with-claude-link     Create CLAUDE.md pointing to @AGENTS.md if absent
  --force                Overwrite existing AGENTS.md and .agent/* files
  --dry-run              Print planned operations without writing files
  -h, --help             Show this help message
EOF
}

log_info() { printf '[INFO] %s\n' "$1"; }
log_ok()   { printf '[OK]   %s\n' "$1"; }
log_skip() { printf '[SKIP] %s\n' "$1"; }

while [ $# -gt 0 ]; do
  case "$1" in
    --name)
      [ $# -ge 2 ] || { echo "Error: --name requires a value" >&2; exit 1; }
      PROJECT_NAME="$2"
      shift 2
      ;;
    --with-claude-link)
      WITH_CLAUDE_LINK=true
      shift
      ;;
    --force)
      FORCE=true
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
    -*)
      echo "Unknown option: $1" >&2
      usage >&2
      exit 1
      ;;
    *)
      if [ -z "$TARGET_REPO" ]; then
        TARGET_REPO="$1"
      else
        echo "Error: unexpected argument '$1'" >&2
        usage >&2
        exit 1
      fi
      shift
      ;;
  esac
done

if [ -z "$TARGET_REPO" ]; then
  echo "Error: <target-repo-path> is required." >&2
  usage >&2
  exit 1
fi

if [ ! -d "$TARGET_REPO" ]; then
  echo "Error: target directory '$TARGET_REPO' does not exist." >&2
  exit 1
fi

TARGET_REPO="$(cd "$TARGET_REPO" && pwd)"
if [ -z "$PROJECT_NAME" ]; then
  PROJECT_NAME="$(basename "$TARGET_REPO")"
fi

render_template() {
  local rel_path="$1"
  local src="$TEMPLATE_DIR/$rel_path"
  local dst="$TARGET_REPO/$rel_path"

  if [ -e "$dst" ] && [ "$FORCE" != true ]; then
    log_skip "$dst already exists (use --force to overwrite)"
    return
  fi

  if [ "$DRY_RUN" = true ]; then
    log_info "[dry-run] write $dst (project: $PROJECT_NAME)"
    return
  fi

  mkdir -p "$(dirname "$dst")"
  PROJECT_NAME_ENV="$PROJECT_NAME" awk '{gsub(/\[PROJECT_NAME\]/, ENVIRON["PROJECT_NAME_ENV"]); print}' "$src" > "$dst"
  log_ok "Created $dst"
}

render_template "AGENTS.md"
render_template ".agent/memory/preferences.md"
render_template ".agent/memory/decisions.md"
render_template ".agent/instructions/working-method.md"
render_template ".agent/instructions/architecture.md"
render_template ".agent/instructions/runbook.md"
render_template ".agent/instructions/security.md"

if [ "$WITH_CLAUDE_LINK" = true ]; then
  CLAUDE_FILE="$TARGET_REPO/CLAUDE.md"
  if [ -e "$CLAUDE_FILE" ] && [ "$FORCE" != true ]; then
    log_skip "$CLAUDE_FILE already exists"
  elif [ "$DRY_RUN" = true ]; then
    log_info "[dry-run] write $CLAUDE_FILE -> @AGENTS.md"
  else
    printf '@AGENTS.md\n' > "$CLAUDE_FILE"
    log_ok "Created $CLAUDE_FILE"
  fi
fi

log_info "Customize $TARGET_REPO/.agent/ with your project commands, stack, and security rules."

#!/usr/bin/env bash
# Opt-in helper to create event-driven or prechecked Orca Bot automations.

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PROMPTS_DIR="$REPO_ROOT/templates/orca/automations/prompts"

PRESET=""
BOT_NAME="Bot"
GH_REPO=""
WORKSPACE=""
TIME_HHMM="09:00"
RESULTS_TO=""
AGENT_ID=""
MODEL_ID=""
EFFORT_LEVEL=""
AUTOMATION_NAME=""
DRY_RUN=false

usage() {
  cat <<'EOF'
Usage: setup-automation.sh --preset <preset> [options]

Presets:
  pr-auto-review        Event-driven PR review (--on github.pr_opened, --runs-in new)
  ci-failure-triage     Event-driven CI failure triage (--on github.ci_failed, --runs-in new)
  daily-backlog-digest  Weekday digest with zero-token --precheck (--runs-in new)

Options:
  --preset <name>        Required preset name
  --bot <name>           Orca bot name (default: Bot)
  --repo <owner/repo>    GitHub repository (required for PR/CI presets; optional for digest)
  --workspace <path>     Local project path with backlog/ (optional for digest)
  --time <HH:MM>         Schedule time for daily-backlog-digest (default: 09:00)
  --results-to <target>  Override Orca --results-to (chat|thread|owner|none|channel:<ch>)
  --name <name>          Override automation display name
  --agent <id>           Optional override agent for --runs-in new
  --model <id>           Optional override model ID
  --effort <level>       Optional override reasoning effort (requires --model)
  --dry-run              Print the exact 'orca automations create' command without running it
  -h, --help             Show this help message
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    --preset)
      [ $# -ge 2 ] || { echo "Error: --preset requires a value" >&2; exit 1; }
      PRESET="$2"
      shift 2
      ;;
    --bot)
      [ $# -ge 2 ] || { echo "Error: --bot requires a value" >&2; exit 1; }
      BOT_NAME="$2"
      shift 2
      ;;
    --repo)
      [ $# -ge 2 ] || { echo "Error: --repo requires a value" >&2; exit 1; }
      GH_REPO="$2"
      shift 2
      ;;
    --workspace)
      [ $# -ge 2 ] || { echo "Error: --workspace requires a value" >&2; exit 1; }
      WORKSPACE="$2"
      shift 2
      ;;
    --time)
      [ $# -ge 2 ] || { echo "Error: --time requires a value" >&2; exit 1; }
      TIME_HHMM="$2"
      shift 2
      ;;
    --results-to)
      [ $# -ge 2 ] || { echo "Error: --results-to requires a value" >&2; exit 1; }
      RESULTS_TO="$2"
      shift 2
      ;;
    --name)
      [ $# -ge 2 ] || { echo "Error: --name requires a value" >&2; exit 1; }
      AUTOMATION_NAME="$2"
      shift 2
      ;;
    --agent)
      [ $# -ge 2 ] || { echo "Error: --agent requires a value" >&2; exit 1; }
      AGENT_ID="$2"
      shift 2
      ;;
    --model)
      [ $# -ge 2 ] || { echo "Error: --model requires a value" >&2; exit 1; }
      MODEL_ID="$2"
      shift 2
      ;;
    --effort)
      [ $# -ge 2 ] || { echo "Error: --effort requires a value" >&2; exit 1; }
      EFFORT_LEVEL="$2"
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

if [ -z "$PRESET" ]; then
  echo "Error: --preset is required." >&2
  usage >&2
  exit 1
fi

if [ -n "$EFFORT_LEVEL" ] && [ -z "$MODEL_ID" ]; then
  echo "Error: --effort requires --model." >&2
  exit 1
fi

if [ -n "$GH_REPO" ]; then
  case "$GH_REPO" in
    */*)
      if ! printf '%s' "$GH_REPO" | grep -Eq '^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$'; then
        echo "Error: invalid --repo '$GH_REPO' (expected owner/repo)." >&2
        exit 1
      fi
      ;;
    *)
      echo "Error: invalid --repo '$GH_REPO' (expected owner/repo)." >&2
      exit 1
      ;;
  esac
fi

if [ -n "$WORKSPACE" ] && [ ! -d "$WORKSPACE" ]; then
  echo "Error: --workspace directory '$WORKSPACE' does not exist." >&2
  exit 1
fi

render_prompt() {
  local template_file="$1"
  REPO_VAL="${GH_REPO:-none}" WORKSPACE_VAL="${WORKSPACE:-none}" \
    awk '{gsub(/\[REPO\]/, ENVIRON["REPO_VAL"]); gsub(/\[WORKSPACE\]/, ENVIRON["WORKSPACE_VAL"]); print}' "$template_file"
}

CMD=(orca automations create --bot "$BOT_NAME" --runs-in new)

case "$PRESET" in
  pr-auto-review)
    if [ -z "$GH_REPO" ]; then
      echo "Error: --repo <owner/repo> is required for pr-auto-review." >&2
      exit 1
    fi
    AUTOMATION_NAME="${AUTOMATION_NAME:-Auto PR Review ($GH_REPO)}"
    RESULTS_TO="${RESULTS_TO:-thread}"
    PROMPT_TEXT="$(render_prompt "$PROMPTS_DIR/pr-auto-review.md")"
    CMD+=(--name "$AUTOMATION_NAME" --on "github.pr_opened in=$GH_REPO" --results-to "$RESULTS_TO" --prompt "$PROMPT_TEXT")
    ;;
  ci-failure-triage)
    if [ -z "$GH_REPO" ]; then
      echo "Error: --repo <owner/repo> is required for ci-failure-triage." >&2
      exit 1
    fi
    AUTOMATION_NAME="${AUTOMATION_NAME:-CI Failure Triage ($GH_REPO)}"
    RESULTS_TO="${RESULTS_TO:-chat}"
    PROMPT_TEXT="$(render_prompt "$PROMPTS_DIR/ci-failure-triage.md")"
    CMD+=(--name "$AUTOMATION_NAME" --on "github.ci_failed in=$GH_REPO" --results-to "$RESULTS_TO" --prompt "$PROMPT_TEXT")
    ;;
  daily-backlog-digest)
    if [ -z "$GH_REPO" ] && [ -z "$WORKSPACE" ]; then
      echo "Error: provide at least --repo <owner/repo> or --workspace <path> for daily-backlog-digest." >&2
      exit 1
    fi
    LABEL="${GH_REPO:-$(basename "$WORKSPACE")}"
    AUTOMATION_NAME="${AUTOMATION_NAME:-Daily Digest ($LABEL)}"
    RESULTS_TO="${RESULTS_TO:-chat}"
    PROMPT_TEXT="$(render_prompt "$PROMPTS_DIR/daily-backlog-digest.md")"

    # Zero-token precheck: exits 0 only when there are open PRs or active/blocked backlog tasks.
    PRECHECK_CMD=""
    if [ -n "$GH_REPO" ]; then
      PR_CHECK="(command -v gh >/dev/null 2>&1 && [ \"\$(gh pr list -R '$GH_REPO' --state open --json number --jq 'length' 2>/dev/null || echo 0)\" -gt 0 ])"
      PRECHECK_CMD="$PR_CHECK"
    fi
    if [ -n "$WORKSPACE" ]; then
      WORKSPACE_Q="$(printf '%q' "$WORKSPACE")"
      BL_CHECK="(command -v backlog >/dev/null 2>&1 && [ -d $WORKSPACE_Q/backlog ] && (cd $WORKSPACE_Q && backlog task list --plain 2>/dev/null | grep -qiE 'In Progress|needs-fix|blocked'))"
      if [ -n "$PRECHECK_CMD" ]; then
        PRECHECK_CMD="$PRECHECK_CMD || $BL_CHECK"
      else
        PRECHECK_CMD="$BL_CHECK"
      fi
    fi

    CMD+=(--name "$AUTOMATION_NAME" --trigger weekdays --time "$TIME_HHMM" --precheck "$PRECHECK_CMD" --results-to "$RESULTS_TO" --prompt "$PROMPT_TEXT")
    ;;
  *)
    echo "Error: unknown preset '$PRESET'." >&2
    usage >&2
    exit 1
    ;;
esac

if [ -n "$AGENT_ID" ]; then
  CMD+=(--agent "$AGENT_ID")
fi
if [ -n "$MODEL_ID" ]; then
  CMD+=(--model "$MODEL_ID")
fi
if [ -n "$EFFORT_LEVEL" ]; then
  CMD+=(--effort "$EFFORT_LEVEL")
fi

if [ "$DRY_RUN" = true ]; then
  printf '[DRY-RUN] Planned command:\n '
  for arg in "${CMD[@]}"; do
    printf ' %q' "$arg"
  done
  printf '\n'
  exit 0
fi

if ! command -v orca >/dev/null 2>&1; then
  echo "Error: 'orca' CLI not found in PATH." >&2
  exit 1
fi

"${CMD[@]}"

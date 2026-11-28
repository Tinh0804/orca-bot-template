#!/usr/bin/env bash

  set -uo pipefail

  STATE="$(cat)"

  if ! command -v jq >/dev/null 2>&1; then
    printf ' jq is required '
    exit 0
  fi

  # ANSI colors
  RESET=$'\033[0m'
  BOLD=$'\033[1m'
  MUTED=$'\033[38;5;245m'
  CYAN=$'\033[38;5;117m'
  PURPLE=$'\033[38;5;141m'
  GREEN=$'\033[38;5;114m'
  YELLOW=$'\033[38;5;221m'
  RED=$'\033[38;5;203m'

  # Workspace: chỉ lấy hai thư mục cuối.
  CWD="$(printf '%s' "$STATE" | jq -r '.workspace.current_dir // .cwd // empty')"

  WORKSPACE="$(printf '%s' "$CWD" | awk -F/ '
    NF >= 2 { print $(NF - 1) "/" $NF; next }
    NF == 1 { print $NF }
  ')"
  WORKSPACE="${WORKSPACE:-no-workspace}"

  # Git branch: ưu tiên payload Antigravity, fallback sang Git trực tiếp.
  BRANCH="$(printf '%s' "$STATE" | jq -r '.vcs.branch // empty')"

  if [ -z "$BRANCH" ] && [ -n "$CWD" ]; then
    BRANCH="$(git -C "$CWD" branch --show-current 2>/dev/null || true)"
  fi

  if [ -z "$BRANCH" ] && [ -n "$CWD" ]; then
    BRANCH="$(git -C "$CWD" rev-parse --short HEAD 2>/dev/null || true)"
  fi

  BRANCH="${BRANCH:-no-git}"

  # Trạng thái clean/dirty của Git.
  GIT_STATE="$(printf '%s' "$STATE" | jq -r '
    if .vcs.dirty == true then "dirty"
    elif .vcs.dirty == false then "clean"
    else "unknown"
    end
  ')"

  if [ "$GIT_STATE" = "unknown" ] && [ -n "$CWD" ]; then
    if git -C "$CWD" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
      if [ -n "$(git -C "$CWD" status --porcelain 2>/dev/null)" ]; then
        GIT_STATE="dirty"
      else
        GIT_STATE="clean"
      fi
    fi
  fi

# Đếm thay đổi Git theo file:
  # + file mới, ~ file cập nhật/rename, - file đã xóa.
  ADDED=0
  MODIFIED=0
  DELETED=0

  if [ -n "$CWD" ] && git -C "$CWD" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    while IFS= read -r GIT_LINE; do
      [ -z "$GIT_LINE" ] && continue

      GIT_CODE="${GIT_LINE:0:2}"

      # Ưu tiên xóa, sau đó mới thêm, sau đó cập nhật.
      if [[ "$GIT_CODE" == *D* ]]; then
        ((DELETED++))
      elif [[ "$GIT_CODE" == "??" || "$GIT_CODE" == *A* ]]; then
        ((ADDED++))
      elif [[ "$GIT_CODE" == *M* || "$GIT_CODE" == *R* || "$GIT_CODE" == *C* || "$GIT_CODE" == *T* ]]; then
        ((MODIFIED++))
      fi
    done < <(git -C "$CWD" status --porcelain 2>/dev/null)
  fi

  TOTAL_CHANGES=$((ADDED + MODIFIED + DELETED))

  if [ "$TOTAL_CHANGES" -eq 0 ]; then
    GIT_STATUS_TEXT="✓"
    GIT_STATUS_RENDER="${GREEN}✓${RESET}"
  else
    GIT_STATUS_TEXT=""
    GIT_STATUS_RENDER=""

    if [ "$ADDED" -gt 0 ]; then
      GIT_STATUS_TEXT="+${ADDED} "
      GIT_STATUS_RENDER="${GIT_STATUS_RENDER}${GREEN}+${ADDED}${RESET} "
    fi

    if [ "$MODIFIED" -gt 0 ]; then
      GIT_STATUS_TEXT="${GIT_STATUS_TEXT}~${MODIFIED} "
      GIT_STATUS_RENDER="${GIT_STATUS_RENDER}${YELLOW}~${MODIFIED}${RESET} "
    fi

    if [ "$DELETED" -gt 0 ]; then
      GIT_STATUS_TEXT="${GIT_STATUS_TEXT}-${DELETED}"
      GIT_STATUS_RENDER="${GIT_STATUS_RENDER}${RED}-${DELETED}${RESET}"
    fi
  fi

  # Context usage.
  CONTEXT_PERCENT="$(printf '%s' "$STATE" | jq -r '.context_window.used_percentage // 0')"

  if [[ "$CONTEXT_PERCENT" =~ ^[0-9]+([.][0-9]+)?$ ]]; then
    CONTEXT_PERCENT="$(awk -v value="$CONTEXT_PERCENT" 'BEGIN { printf "%.0f", value }')"
  else
    CONTEXT_PERCENT="0"
  fi

  if [ "$CONTEXT_PERCENT" -ge 90 ]; then
    CONTEXT_COLOR="$RED"
  elif [ "$CONTEXT_PERCENT" -ge 70 ]; then
    CONTEXT_COLOR="$YELLOW"
  else
    CONTEXT_COLOR="$GREEN"
  fi

  # Text thuần để đo khoảng cách căn phải.
  LEFT_TEXT=" 󰉋 ${WORKSPACE} · ${BRANCH} ${GIT_STATUS_TEXT} "
  RIGHT_TEXT=" ctx ${CONTEXT_PERCENT}% "

  # Text có màu để render.
  LEFT_RENDER=" ${CYAN}󰉋${RESET} ${BOLD}${WORKSPACE}${RESET} ${MUTED}·${RESET} ${PURPLE}${BRANCH}${RESET} ${GIT_STATUS_RENDER} "
  RIGHT_RENDER=" ${MUTED}ctx${RESET} ${CONTEXT_COLOR}${CONTEXT_PERCENT}%${RESET} "

  TERMINAL_WIDTH="$(printf '%s' "$STATE" | jq -r '.terminal_width // 100')"
  LEFT_WIDTH="$(printf '%s' "$LEFT_TEXT" | wc -m | tr -d ' ')"
  RIGHT_WIDTH="$(printf '%s' "$RIGHT_TEXT" | wc -m | tr -d ' ')"
  GAP=$((TERMINAL_WIDTH - LEFT_WIDTH - RIGHT_WIDTH))

  if [ "$GAP" -lt 2 ]; then
    printf '%s%s' "$LEFT_RENDER" "$RIGHT_RENDER"
  else
    printf '%s%*s%s' "$LEFT_RENDER" "$GAP" '' "$RIGHT_RENDER"
  fi

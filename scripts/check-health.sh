#!/usr/bin/env bash
# ==============================================================================
# Script Kiểm tra Sức khỏe Hệ thống AGY & Orca Bot (Health Check)
# Tập trung 100% vào Antigravity (AGY) và Orca Platform
# ==============================================================================

set -uo pipefail

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
BOLD='\033[1m'
NC='\033[0m'

pass() { echo -e "  [${GREEN}PASS${NC}] $1"; }
fail() { echo -e "  [${RED}FAIL${NC}] $1"; }
warn() { echo -e "  [${YELLOW}WARN${NC}] $1"; }

TOTAL_CHECKS=0
PASSED_CHECKS=0

check_cmd() {
  local name="$1"
  local cmd="$2"
  ((TOTAL_CHECKS++))
  if command -v "$cmd" >/dev/null 2>&1; then
    local version
    version=$("$cmd" --version 2>&1 | head -n 1 || echo "sẵn sàng")
    pass "$name ($cmd): $version"
    ((PASSED_CHECKS++))
  else
    fail "$name (lệnh '$cmd' chưa có trong PATH)"
  fi
}

check_file() {
  local desc="$1"
  local file="$2"
  local req_exec="${3:-false}"
  ((TOTAL_CHECKS++))
  if [ -f "$file" ]; then
    if [ "$req_exec" = "true" ] && [ ! -x "$file" ]; then
      fail "$desc: Tìm thấy tệp nhưng thiếu quyền thực thi (+x): $file"
    else
      pass "$desc: $file"
      ((PASSED_CHECKS++))
    fi
  else
    fail "$desc: Không tìm thấy: $file"
  fi
}

echo -e "\n${BOLD}${BLUE}======================================================${NC}"
echo -e "${BOLD}${BLUE}   BÁO CÁO KIỂM TRA HỆ THỐNG AGY & ORCA BOT           ${NC}"
echo -e "${BOLD}${BLUE}======================================================${NC}\n"

echo -e "${BOLD}1. Kiểm tra Lõi Thực thi (Execution Engines):${NC}"
check_cmd "Antigravity CLI" "agy"
check_cmd "Orca CLI Shim" "orca"
check_cmd "JSON Processor (Statusline)" "jq"

echo -e "\n${BOLD}2. Kiểm tra Cấu hình Antigravity (~/.gemini/):${NC}"
check_file "Cài đặt Settings" "$HOME/.gemini/antigravity-cli/settings.json"
check_file "Powerline Statusline" "$HOME/.gemini/antigravity-cli/statusline.sh" "true"
check_file "Quy tắc GEMINI.md" "$HOME/.gemini/GEMINI.md"
check_file "Hooks Vòng đời" "$HOME/.gemini/config/hooks.json"
check_file "Cấu hình MCP" "$HOME/.gemini/config/mcp_config.json"

echo -e "\n${BOLD}3. Kiểm tra Cấu hình Orca Bot Zip (~/.orca/bots/zip-2/):${NC}"
check_file "Identity Bot (bot.json)" "$HOME/.orca/bots/zip-2/bot.json"
check_file "Soul Document (SOUL.md)" "$HOME/.orca/bots/zip-2/SOUL.md"
check_file "Bộ nhớ Bất biến (MEMORY.md)" "$HOME/.orca/bots/zip-2/MEMORY.md"
check_file "SOP Điều phối (orchestration-automation.md)" "$HOME/.orca/bots/zip-2/memory/orchestration-automation.md"
check_file "Skill Xử lý PR (SKILL.md)" "$HOME/.orca/bots/zip-2/skills/pr-auto-orchestration/SKILL.md"

echo -e "\n${BOLD}4. Kiểm tra Tương tác Giữa Orca và AGY:${NC}"
((TOTAL_CHECKS++))
if [ -f "$HOME/.orca/bots/zip-2/bot.json" ] && grep -q '"agent": "antigravity"' "$HOME/.orca/bots/zip-2/bot.json"; then
  pass "Bot Zip được liên kết chính xác với Agent Engine 'antigravity'."
  ((PASSED_CHECKS++))
else
  fail "Bot Zip chưa được cấu hình agent là 'antigravity'."
fi

echo -e "\n${BOLD}======================================================${NC}"
if [ "$PASSED_CHECKS" -eq "$TOTAL_CHECKS" ]; then
  echo -e "${GREEN}${BOLD}TỔNG KẾT: $PASSED_CHECKS/$TOTAL_CHECKS TIÊU CHÍ ĐẠT HOÀN HẢO 100%!${NC}"
  echo -e "Hệ thống AGY và Orca Bot của bạn đã sẵn sàng hoạt động tối ưu."
else
  echo -e "${YELLOW}${BOLD}TỔNG KẾT: $PASSED_CHECKS/$TOTAL_CHECKS TIÊU CHÍ ĐÃ ĐẠT.${NC}"
  echo -e "Vui lòng xem lại các mục [FAIL] ở trên để hoàn thiện thiết lập."
fi
echo -e "${BOLD}======================================================${NC}\n"

#!/usr/bin/env bash
# ==============================================================================
# Script Cài đặt & Cấu hình AGY và Orca Bot (Ubuntu / Linux)
# Tự động nhận diện thư mục Home ($HOME) và User ($USER) trên mọi máy
# ==============================================================================

set -euo pipefail

GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

log_info() { echo -e "${BLUE}[INFO]${NC} $1"; }
log_success() { echo -e "${GREEN}[OK]${NC} $1"; }
log_warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }

# Tự động xác định thư mục repo dù người dùng clone ở bất kỳ đâu
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TARGET_HOME="$HOME"

echo -e "${GREEN}======================================================${NC}"
echo -e "${GREEN}   Cài đặt & Cấu hình AGY và Orca Bot (Ubuntu/Linux)  ${NC}"
echo -e "${GREEN}======================================================${NC}"
log_info "Thư mục nguồn (Repo): $REPO_ROOT"
log_info "Thư mục đích người dùng: $TARGET_HOME"

# 1. Kiểm tra công cụ jq cho statusline
log_info "1. Kiểm tra tiện ích jq cho statusline..."
if ! command -v jq >/dev/null 2>&1; then
  log_info "Đang cài đặt jq..."
  sudo apt-get update -y && sudo apt-get install -y jq
fi
log_success "jq đã sẵn sàng."

# 2. Cài đặt font FiraCode Nerd Font cho hiển thị statusline
log_info "2. Thiết lập FiraCode Nerd Font cho terminal..."
FONT_DIR="$TARGET_HOME/.local/share/fonts"
mkdir -p "$FONT_DIR"
if ! fc-list : family 2>/dev/null | grep -qi "FiraCode Nerd Font"; then
  TEMP_FONT_DIR=$(mktemp -d)
  cd "$TEMP_FONT_DIR"
  wget -q --show-progress https://github.com/ryanoasis/nerd-fonts/releases/latest/download/FiraCode.zip -O FiraCode.zip
  unzip -q -o FiraCode.zip
  cp *.ttf "$FONT_DIR/"
  cd "$REPO_ROOT"
  rm -rf "$TEMP_FONT_DIR"
  fc-cache -fv >/dev/null 2>&1
  log_success "Đã cài đặt FiraCode Nerd Font."
else
  log_success "FiraCode Nerd Font đã sẵn sàng."
fi

# 3. Cấu hình Antigravity (~/.gemini/) với đường dẫn động cho người dùng
log_info "3. Cấu hình Antigravity (AGY)..."
mkdir -p "$TARGET_HOME/.gemini/antigravity-cli" "$TARGET_HOME/.gemini/config" "$TARGET_HOME/.gemini/config/scripts" "$TARGET_HOME/.local/bin"

# Tự động thay thế placeholder __USER_HOME__ bằng đường dẫn $HOME thực tế của máy
sed "s|__USER_HOME__|$TARGET_HOME|g" "$REPO_ROOT/templates/gemini/settings.json" > "$TARGET_HOME/.gemini/antigravity-cli/settings.json"
sed "s|__USER_HOME__|$TARGET_HOME|g" "$REPO_ROOT/templates/gemini/hooks.json" > "$TARGET_HOME/.gemini/config/hooks.json"
sed "s|__USER_HOME__|$TARGET_HOME|g" "$REPO_ROOT/templates/gemini/mcp_config.json" > "$TARGET_HOME/.gemini/config/mcp_config.json"

cp "$REPO_ROOT/templates/gemini/statusline.sh" "$TARGET_HOME/.gemini/antigravity-cli/statusline.sh"
chmod +x "$TARGET_HOME/.gemini/antigravity-cli/statusline.sh"
cp "$REPO_ROOT/templates/gemini/GEMINI.md" "$TARGET_HOME/.gemini/GEMINI.md"
log_success "Đã đồng bộ cấu hình ~/.gemini/ (Settings, Statusline, Rules, Hooks, MCP)."

# 4. Thiết lập Orca CLI Shim (~/.local/bin/orca)
log_info "4. Thiết lập Orca CLI Shim..."
cp "$REPO_ROOT/templates/orca/linux-orca-cli-shim/orca" "$TARGET_HOME/.local/bin/orca"
chmod +x "$TARGET_HOME/.local/bin/orca"
log_success "Đã cài đặt shim tại $TARGET_HOME/.local/bin/orca."

# 5. Thiết lập Orca Bot Zip (~/.orca/bots/zip-2/)
log_info "5. Thiết lập môi trường Bot Zip..."
BOT_DIR="$TARGET_HOME/.orca/bots/zip-2"
mkdir -p "$BOT_DIR/memory/journal" "$BOT_DIR/skills/pr-auto-orchestration"

cp "$REPO_ROOT/templates/orca/bot/bot.json" "$BOT_DIR/bot.json"
cp "$REPO_ROOT/templates/orca/bot/SOUL.md" "$BOT_DIR/SOUL.md"
cp "$REPO_ROOT/templates/orca/bot/MEMORY.md" "$BOT_DIR/MEMORY.md"
cp "$REPO_ROOT/templates/orca/bot/memory/orchestration-automation.md" "$BOT_DIR/memory/orchestration-automation.md"
cp "$REPO_ROOT/templates/orca/bot/skills/pr-auto-orchestration/SKILL.md" "$BOT_DIR/skills/pr-auto-orchestration/SKILL.md"

touch "$BOT_DIR/memory/journal/$(date +'%Y-%m').md"
log_success "Đã cấu hình Bot Zip tại $BOT_DIR."

# 6. Kiểm tra biến môi trường PATH
log_info "6. Kiểm tra biến môi trường PATH..."
if ! echo "$PATH" | grep -q "$TARGET_HOME/.local/bin"; then
  echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$TARGET_HOME/.bashrc"
  log_success "Đã thêm ~/.local/bin vào ~/.bashrc"
fi

echo -e "\n${GREEN}======================================================${NC}"
echo -e "${GREEN}   CÀI ĐẶT AGY & ORCA HOÀN TẤT THÀNH CÔNG!          ${NC}"
echo -e "${GREEN}======================================================${NC}"
echo -e "Chạy kiểm tra hệ thống: bash $REPO_ROOT/scripts/check-health.sh"

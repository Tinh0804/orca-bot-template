#!/usr/bin/env bash
# ==============================================================================
# Script Cài đặt Tự động AGY & Orca Bot cho Ubuntu / Debian Linux
# Repository: setup-agy-and-bot-orca
# ==============================================================================

set -euo pipefail

# Màu hiển thị
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

log_info() { echo -e "${BLUE}[INFO]${NC} $1"; }
log_success() { echo -e "${GREEN}[OK]${NC} $1"; }
log_warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
log_error() { echo -e "${RED}[ERROR]${NC} $1"; }

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo -e "${GREEN}======================================================${NC}"
echo -e "${GREEN}   Khởi chạy Cài đặt AGY & Orca Bot (Ubuntu / Linux)  ${NC}"
echo -e "${GREEN}======================================================${NC}"

# 1. Kiểm tra quyền sudo và cài đặt dependencies cơ bản
log_info "1. Cập nhật hệ thống và cài đặt gói dependencies..."
if command -v apt-get >/dev/null 2>&1; then
  sudo apt-get update -y
  sudo apt-get install -y \
    curl wget git jq build-essential ca-certificates gnupg \
    lsb-release unzip fontconfig sqlite3 libsqlite3-dev ffmpeg
  log_success "Đã cài đặt các gói hệ thống cần thiết."
else
  log_warn "Không tìm thấy apt-get. Vui lòng đảm bảo các gói (curl, git, jq, unzip, sqlite3) đã được cài đặt."
fi

# 2. Cài đặt FiraCode Nerd Font
log_info "2. Thiết lập FiraCode Nerd Font cho Terminal..."
FONT_DIR="$HOME/.local/share/fonts"
mkdir -p "$FONT_DIR"
if ! fc-list : family | grep -qi "FiraCode Nerd Font"; then
  TEMP_FONT_DIR=$(mktemp -d)
  cd "$TEMP_FONT_DIR"
  wget -q --show-progress https://github.com/ryanoasis/nerd-fonts/releases/latest/download/FiraCode.zip -O FiraCode.zip
  unzip -q -o FiraCode.zip
  cp *.ttf "$FONT_DIR/"
  cd "$REPO_ROOT"
  rm -rf "$TEMP_FONT_DIR"
  fc-cache -fv >/dev/null 2>&1
  log_success "Đã cài đặt FiraCode Nerd Font thành công."
else
  log_success "FiraCode Nerd Font đã sẵn sàng."
fi

# 3. Kiểm tra hoặc cài đặt Node.js & Bun
log_info "3. Kiểm tra Node.js và Bun runtime..."
if ! command -v node >/dev/null 2>&1; then
  log_info "Cài đặt NVM và Node.js v24 LTS..."
  curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.1/install.sh | bash
  export NVM_DIR="$HOME/.nvm"
  [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
  nvm install 24
  nvm use 24
  nvm alias default 24
fi
log_success "Node.js: $(node -v) | npm: $(npm -v)"

if ! command -v bun >/dev/null 2>&1; then
  log_info "Cài đặt Bun runtime..."
  curl -fsSL https://bun.sh/install | bash
  export BUN_INSTALL="$HOME/.bun"
  export PATH="$BUN_INSTALL/bin:$PATH"
fi
log_success "Bun: $(bun -v)"

# 4. Kiểm tra GitHub CLI
log_info "4. Kiểm tra GitHub CLI (gh)..."
if ! command -v gh >/dev/null 2>&1; then
  log_info "Đang cài đặt gh CLI..."
  type -p wget >/dev/null || sudo apt-get install wget -y
  sudo mkdir -p -m 755 /etc/apt/keyrings
  wget -qO- https://cli.github.com/packages/githubcli-archive-keyring.gpg | sudo tee /etc/apt/keyrings/githubcli-archive-keyring.gpg > /dev/null
  sudo chmod go+r /etc/apt/keyrings/githubcli-archive-keyring.gpg
  echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" | sudo tee /etc/apt/sources.list.d/github-cli.list > /dev/null
  sudo apt-get update -y
  sudo apt-get install gh -y
fi
log_success "GitHub CLI: $(gh --version | head -n 1)"

# 5. Cấu hình Antigravity (~/.gemini/)
log_info "5. Cấu hình Antigravity (AGY)..."
mkdir -p "$HOME/.gemini/antigravity-cli" "$HOME/.gemini/config" "$HOME/.gemini/config/scripts" "$HOME/.local/bin"

cp "$REPO_ROOT/templates/gemini/settings.json" "$HOME/.gemini/antigravity-cli/settings.json"
cp "$REPO_ROOT/templates/gemini/statusline.sh" "$HOME/.gemini/antigravity-cli/statusline.sh"
chmod +x "$HOME/.gemini/antigravity-cli/statusline.sh"
cp "$REPO_ROOT/templates/gemini/GEMINI.md" "$HOME/.gemini/GEMINI.md"
cp "$REPO_ROOT/templates/gemini/hooks.json" "$HOME/.gemini/config/hooks.json"
cp "$REPO_ROOT/templates/gemini/mcp_config.json" "$HOME/.gemini/config/mcp_config.json"
log_success "Đã cập nhật cấu hình ~/.gemini/ hoàn tất."

# 6. Thiết lập Orca CLI Shim (~/.local/bin/orca)
log_info "6. Thiết lập Orca CLI Shim..."
cp "$REPO_ROOT/templates/orca/linux-orca-cli-shim/orca" "$HOME/.local/bin/orca"
chmod +x "$HOME/.local/bin/orca"
log_success "Đã cài đặt shim tại $HOME/.local/bin/orca."

# 7. Thiết lập Orca Bot Zip (~/.orca/bots/zip-2/)
log_info "7. Thiết lập môi trường Bot Zip..."
BOT_DIR="$HOME/.orca/bots/zip-2"
mkdir -p "$BOT_DIR/memory/journal" "$BOT_DIR/skills/pr-auto-orchestration"

cp "$REPO_ROOT/templates/orca/bot/bot.json" "$BOT_DIR/bot.json"
cp "$REPO_ROOT/templates/orca/bot/SOUL.md" "$BOT_DIR/SOUL.md"
cp "$REPO_ROOT/templates/orca/bot/MEMORY.md" "$BOT_DIR/MEMORY.md"
cp "$REPO_ROOT/templates/orca/bot/memory/orchestration-automation.md" "$BOT_DIR/memory/orchestration-automation.md"
cp "$REPO_ROOT/templates/orca/bot/skills/pr-auto-orchestration/SKILL.md" "$BOT_DIR/skills/pr-auto-orchestration/SKILL.md"

CURRENT_MONTH=$(date +"%Y-%m")
touch "$BOT_DIR/memory/journal/$CURRENT_MONTH.md"
log_success "Đã thiết lập bot Zip tại $BOT_DIR."

# 8. Cập nhật PATH trong ~/.bashrc
log_info "8. Kiểm tra biến môi trường PATH..."
if ! grep -q 'export PATH="$HOME/.local/bin:$PATH"' "$HOME/.bashrc"; then
  echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$HOME/.bashrc"
  log_success "Đã thêm ~/.local/bin vào ~/.bashrc"
fi

echo -e "\n${GREEN}======================================================${NC}"
echo -e "${GREEN}   CÀI ĐẶT HOÀN TẤT THÀNH CÔNG TRÊN UBUNTU!          ${NC}"
echo -e "${GREEN}======================================================${NC}"
echo -e "Bước tiếp theo:"
echo -e "1. Chạy: source ~/.bashrc"
echo -e "2. Kiểm tra xác thực GitHub: gh auth login"
echo -e "3. Chạy kiểm tra hệ thống: bash $REPO_ROOT/scripts/check-health.sh"

#!/usr/bin/env bash
# ==============================================================================
# Script Cài đặt Tự động AGY & Orca Bot cho macOS
# Repository: setup-agy-and-bot-orca
# ==============================================================================

set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

log_info() { echo -e "${BLUE}[INFO]${NC} $1"; }
log_success() { echo -e "${GREEN}[OK]${NC} $1"; }
log_warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
log_error() { echo -e "${RED}[ERROR]${NC} $1"; }

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo -e "${GREEN}======================================================${NC}"
echo -e "${GREEN}   Khởi chạy Cài đặt AGY & Orca Bot (macOS)           ${NC}"
echo -e "${GREEN}======================================================${NC}"

# 1. Kiểm tra Homebrew
if ! command -v brew >/dev/null 2>&1; then
  log_info "Homebrew chưa được cài đặt. Đang tiến hành cài đặt..."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  if [[ $(uname -m) == 'arm64' ]]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
  else
    eval "$(/usr/local/bin/brew shellenv)"
  fi
fi
log_success "Homebrew: $(brew --version | head -n 1)"

# 2. Cài đặt Packages
log_info "Cài đặt các gói tiện ích qua Homebrew..."
brew install git gh jq wget curl sqlite ffmpeg || true
brew install --cask font-fira-code-nerd-font || true
log_success "Đã cài đặt các gói Homebrew."

# 3. Node.js & Bun
if ! command -v node >/dev/null 2>&1; then
  log_info "Cài đặt NVM & Node 24..."
  curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.1/install.sh | bash
  export NVM_DIR="$HOME/.nvm"
  [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
  nvm install 24 && nvm use 24 && nvm alias default 24
fi
log_success "Node.js: $(node -v)"

if ! command -v bun >/dev/null 2>&1; then
  log_info "Cài đặt Bun..."
  curl -fsSL https://bun.sh/install | bash
  export BUN_INSTALL="$HOME/.bun"
  export PATH="$BUN_INSTALL/bin:$PATH"
fi
log_success "Bun: $(bun -v)"

# 4. Cấu hình Antigravity
log_info "Sao chép cấu hình Antigravity vào ~/.gemini/..."
mkdir -p "$HOME/.gemini/antigravity-cli" "$HOME/.gemini/config" "$HOME/.local/bin"

cp "$REPO_ROOT/templates/gemini/settings.json" "$HOME/.gemini/antigravity-cli/settings.json"
cp "$REPO_ROOT/templates/gemini/statusline.sh" "$HOME/.gemini/antigravity-cli/statusline.sh"
chmod +x "$HOME/.gemini/antigravity-cli/statusline.sh"
cp "$REPO_ROOT/templates/gemini/GEMINI.md" "$HOME/.gemini/GEMINI.md"
cp "$REPO_ROOT/templates/gemini/hooks.json" "$HOME/.gemini/config/hooks.json"
cp "$REPO_ROOT/templates/gemini/mcp_config.json" "$HOME/.gemini/config/mcp_config.json"
log_success "Đã cập nhật ~/.gemini/ thành công."

# 5. Shim Orca trên macOS
log_info "Tạo Orca CLI Shim cho macOS..."
cat << 'EOF' > "$HOME/.local/bin/orca"
#!/usr/bin/env bash
ORCA_APP="/Applications/Orca.app/Contents/MacOS/orca"
ORCA_IDE="/Applications/Orca.app/Contents/MacOS/orca-ide"

if [ -x "$ORCA_APP" ]; then
  exec "$ORCA_APP" "$@"
elif [ -x "$ORCA_IDE" ]; then
  exec "$ORCA_IDE" "$@"
elif command -v orca-ide >/dev/null 2>&1; then
  exec orca-ide "$@"
else
  echo "Error: Orca application not found in /Applications. Please install Orca.app." >&2
  exit 1
fi
EOF
chmod +x "$HOME/.local/bin/orca"
log_success "Đã tạo shim tại $HOME/.local/bin/orca"

# 6. Bot Zip
log_info "Thiết lập cấu hình Bot Zip..."
BOT_DIR="$HOME/.orca/bots/zip-2"
mkdir -p "$BOT_DIR/memory/journal" "$BOT_DIR/skills/pr-auto-orchestration"

cp "$REPO_ROOT/templates/orca/bot/bot.json" "$BOT_DIR/bot.json"
cp "$REPO_ROOT/templates/orca/bot/SOUL.md" "$BOT_DIR/SOUL.md"
cp "$REPO_ROOT/templates/orca/bot/MEMORY.md" "$BOT_DIR/MEMORY.md"
cp "$REPO_ROOT/templates/orca/bot/memory/orchestration-automation.md" "$BOT_DIR/memory/orchestration-automation.md"
cp "$REPO_ROOT/templates/orca/bot/skills/pr-auto-orchestration/SKILL.md" "$BOT_DIR/skills/pr-auto-orchestration/SKILL.md"
touch "$BOT_DIR/memory/journal/$(date +'%Y-%m').md"
log_success "Đã thiết lập Bot Zip tại $BOT_DIR."

# 7. Cập nhật ~/.zshrc
if [ -f "$HOME/.zshrc" ] && ! grep -q 'export PATH="$HOME/.local/bin:$PATH"' "$HOME/.zshrc"; then
  echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$HOME/.zshrc"
fi

echo -e "\n${GREEN}======================================================${NC}"
echo -e "${GREEN}   CÀI ĐẶT HOÀN TẤT THÀNH CÔNG TRÊN MACOS!           ${NC}"
echo -e "${GREEN}======================================================${NC}"
echo -e "Lưu ý quan trọng:"
echo -e "1. Cấp quyền Full Disk Access và Accessibility cho Terminal và Orca trong System Settings."
echo -e "2. Chạy: source ~/.zshrc"
echo -e "3. Chạy kiểm tra: bash $REPO_ROOT/scripts/check-health.sh"

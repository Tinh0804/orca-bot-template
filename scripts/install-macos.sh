#!/usr/bin/env bash
# ==============================================================================
# Script Cài đặt & Cấu hình AGY và Orca Bot (macOS)
# Tự động nhận diện thư mục Home ($HOME) và User ($USER) trên macOS
# ==============================================================================

set -euo pipefail

GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

log_info() { echo -e "${BLUE}[INFO]${NC} $1"; }
log_success() { echo -e "${GREEN}[OK]${NC} $1"; }
log_warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TARGET_HOME="$HOME"

echo -e "${GREEN}======================================================${NC}"
echo -e "${GREEN}   Cài đặt & Cấu hình AGY và Orca Bot (macOS)         ${NC}"
echo -e "${GREEN}======================================================${NC}"
log_info "Thư mục nguồn (Repo): $REPO_ROOT"
log_info "Thư mục đích người dùng: $TARGET_HOME"

# 1. Kiểm tra Homebrew và jq
if ! command -v jq >/dev/null 2>&1; then
  log_info "Cài đặt jq hỗ trợ statusline qua Homebrew..."
  brew install jq || true
fi
log_success "jq đã sẵn sàng."

# 2. Cài đặt font FiraCode Nerd Font
if command -v brew >/dev/null 2>&1; then
  log_info "Cài đặt FiraCode Nerd Font..."
  brew install --cask font-fira-code-nerd-font || true
fi

# 3. Cấu hình Antigravity (~/.gemini/) với đường dẫn động
log_info "3. Cấu hình Antigravity (AGY)..."
mkdir -p "$TARGET_HOME/.gemini/antigravity-cli" "$TARGET_HOME/.gemini/config" "$TARGET_HOME/.local/bin"

# Tự động thay thế placeholder __USER_HOME__ bằng đường dẫn $HOME thực tế của máy
sed "s|__USER_HOME__|$TARGET_HOME|g" "$REPO_ROOT/templates/gemini/settings.json" > "$TARGET_HOME/.gemini/antigravity-cli/settings.json"
sed "s|__USER_HOME__|$TARGET_HOME|g" "$REPO_ROOT/templates/gemini/hooks.json" > "$TARGET_HOME/.gemini/config/hooks.json"
sed "s|__USER_HOME__|$TARGET_HOME|g" "$REPO_ROOT/templates/gemini/mcp_config.json" > "$TARGET_HOME/.gemini/config/mcp_config.json"

cp "$REPO_ROOT/templates/gemini/statusline.sh" "$TARGET_HOME/.gemini/antigravity-cli/statusline.sh"
chmod +x "$TARGET_HOME/.gemini/antigravity-cli/statusline.sh"
cp "$REPO_ROOT/templates/gemini/GEMINI.md" "$TARGET_HOME/.gemini/GEMINI.md"
log_success "Đã cập nhật ~/.gemini/ hoàn tất."

# 4. Shim Orca trên macOS
log_info "4. Tạo Orca CLI Shim cho macOS..."
cat << 'EOF' > "$TARGET_HOME/.local/bin/orca"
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
  echo "Lỗi: Không tìm thấy Orca.app trong /Applications." >&2
  exit 1
fi
EOF
chmod +x "$TARGET_HOME/.local/bin/orca"
log_success "Đã tạo shim tại $TARGET_HOME/.local/bin/orca"

# 5. Cấu hình Bot Zip
log_info "5. Thiết lập Bot Zip..."
BOT_DIR="$TARGET_HOME/.orca/bots/zip-2"
mkdir -p "$BOT_DIR/memory/journal" "$BOT_DIR/skills/pr-auto-orchestration"

cp "$REPO_ROOT/templates/orca/bot/bot.json" "$BOT_DIR/bot.json"
cp "$REPO_ROOT/templates/orca/bot/SOUL.md" "$BOT_DIR/SOUL.md"
cp "$REPO_ROOT/templates/orca/bot/MEMORY.md" "$BOT_DIR/MEMORY.md"
cp "$REPO_ROOT/templates/orca/bot/memory/orchestration-automation.md" "$BOT_DIR/memory/orchestration-automation.md"
cp "$REPO_ROOT/templates/orca/bot/skills/pr-auto-orchestration/SKILL.md" "$BOT_DIR/skills/pr-auto-orchestration/SKILL.md"
touch "$BOT_DIR/memory/journal/$(date +'%Y-%m').md"
log_success "Đã cấu hình Bot Zip tại $BOT_DIR."

# 6. Cập nhật PATH
if [ -f "$TARGET_HOME/.zshrc" ] && ! grep -q 'export PATH="$HOME/.local/bin:$PATH"' "$TARGET_HOME/.zshrc"; then
  echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$TARGET_HOME/.zshrc"
fi

echo -e "\n${GREEN}======================================================${NC}"
echo -e "${GREEN}   CÀI ĐẶT AGY & ORCA HOÀN TẤT TRÊN MACOS!           ${NC}"
echo -e "${GREEN}======================================================${NC}"
echo -e "Lưu ý: Cấp quyền Full Disk Access và Accessibility cho Terminal và Orca trong System Settings."
echo -e "Chạy kiểm tra: bash $REPO_ROOT/scripts/check-health.sh"

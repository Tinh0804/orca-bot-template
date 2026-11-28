# Hướng dẫn Thiết lập AGY & Orca trên macOS

Tài liệu này tập trung hướng dẫn cài đặt và cấu hình **Antigravity (AGY)** và **Orca (kèm Bot Zip)** trên macOS (Apple Silicon và Intel).

---

## 1. Yêu cầu Tiên quyết Tối thiểu
- macOS Sonoma (14.0+) hoặc mới hơn.
- Công cụ cơ bản: `jq` (hỗ trợ statusline), FiraCode Nerd Font (`brew install --cask font-fira-code-nerd-font`).
- Terminal: iTerm2, Ghostty hoặc Terminal.app đã đặt font chữ là **FiraCode Nerd Font**.

---

## 2. Phần I: Cài đặt và Cấu hình Antigravity (AGY) trên macOS

### 2.1. Cài đặt Binary `agy`
1. Đặt binary macOS của `agy` vào `~/.local/bin/agy`:
   ```bash
   mkdir -p ~/.local/bin
   cp /path/to/agy-macos ~/.local/bin/agy
   chmod +x ~/.local/bin/agy
   ```
2. Thêm `~/.local/bin` vào `PATH` trong file `~/.zshrc`:
   ```bash
   if ! grep -q '\$HOME/\.local/bin' ~/.zshrc 2>/dev/null; then
     echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.zshrc
   fi
   source ~/.zshrc
   ```
3. Kiểm tra:
   ```bash
   agy --version
   ```

### 2.2. Cấu hình Thư mục `~/.gemini/`
Sao chép cấu hình mẫu từ repository:

```bash
REPO_DIR="$HOME/3.Repo/setup-agy-and-bot-orca"

mkdir -p ~/.gemini/antigravity-cli ~/.gemini/config ~/.gemini/config/scripts

# 1. Settings và Statusline
cp "$REPO_DIR/templates/gemini/settings.json" ~/.gemini/antigravity-cli/settings.json
cp "$REPO_DIR/templates/gemini/statusline.sh" ~/.gemini/antigravity-cli/statusline.sh
chmod +x ~/.gemini/antigravity-cli/statusline.sh

# 2. Quy tắc GEMINI.md
cp "$REPO_DIR/templates/gemini/GEMINI.md" ~/.gemini/GEMINI.md

# 3. Hooks và MCP Config
cp "$REPO_DIR/templates/gemini/hooks.json" ~/.gemini/config/hooks.json
cp "$REPO_DIR/templates/gemini/mcp_config.json" ~/.gemini/config/mcp_config.json
```

---

## 3. Phần II: Cài đặt và Cấu hình Orca Platform & Bot Zip trên macOS

### 3.1. Thiết lập Orca CLI Shim trên macOS
Ứng dụng Orca trên macOS được cài đặt trong `/Applications/Orca.app`. Binary thực thi dòng lệnh nằm trong bundle ứng dụng.

Tạo CLI shim tại `~/.local/bin/orca`:
```bash
cat << 'EOF' > ~/.local/bin/orca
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

chmod +x ~/.local/bin/orca
```

Kiểm tra:
```bash
orca status || orca --version
```

### 3.2. Cấu hình Bot Zip (`~/.orca/bots/zip-2/`)
```bash
REPO_DIR="$HOME/3.Repo/setup-agy-and-bot-orca"
BOT_DIR="$HOME/.orca/bots/zip-2"

mkdir -p "$BOT_DIR/memory/journal" "$BOT_DIR/skills/pr-auto-orchestration"

cp "$REPO_DIR/templates/orca/bot/bot.json" "$BOT_DIR/bot.json"
cp "$REPO_DIR/templates/orca/bot/SOUL.md" "$BOT_DIR/SOUL.md"
cp "$REPO_DIR/templates/orca/bot/MEMORY.md" "$BOT_DIR/MEMORY.md"
cp "$REPO_DIR/templates/orca/bot/memory/orchestration-automation.md" "$BOT_DIR/memory/orchestration-automation.md"
cp "$REPO_DIR/templates/orca/bot/skills/pr-auto-orchestration/SKILL.md" "$BOT_DIR/skills/pr-auto-orchestration/SKILL.md"

touch "$BOT_DIR/memory/journal/$(date +'%Y-%m').md"
```

### 3.3. Cấp quyền Hệ thống trên macOS (Bắt buộc)
Do cơ chế bảo mật TCC của macOS, mở **System Settings -> Privacy & Security**:
- **Full Disk Access:** Bật cho Terminal của bạn (iTerm, Ghostty, Terminal) và `/Applications/Orca.app`.
- **Accessibility:** Bật cho Terminal và Orca (cần thiết để Orca quản lý cửa sổ và tương tác phím).

---

## 4. Kiểm tra Hoạt động (Verification)
Chạy script kiểm tra:
```bash
bash "$REPO_DIR/scripts/check-health.sh"
```

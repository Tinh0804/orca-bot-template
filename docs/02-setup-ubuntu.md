# Hướng dẫn Thiết lập AGY & Orca trên Ubuntu / Linux

Tài liệu này tập trung hướng dẫn cài đặt và cấu hình hai thành phần cốt lõi: **Antigravity (AGY)** và **Orca (kèm Bot Zip)** trên hệ điều hành Ubuntu / Linux.

---

## 1. Yêu cầu Tiên quyết Tối thiểu
- Hệ thống Linux (Ubuntu 22.04 LTS hoặc 24.04 LTS).
- Công cụ hệ thống cơ bản: `git`, `jq`, `unzip`, `fontconfig` (để hỗ trợ statusline).
- Font chữ Nerd Fonts (khuyến nghị **FiraCode Nerd Font**) để hiển thị biểu tượng trên thanh statusline của AGY.

---

## 2. Phần I: Cài đặt và Cấu hình Antigravity (AGY)

### 2.1. Cài đặt Binary `agy`
1. Đặt binary thực thi `agy` vào thư mục `~/.local/bin/agy`:
   ```bash
   mkdir -p ~/.local/bin
   cp /path/to/agy ~/.local/bin/agy
   chmod +x ~/.local/bin/agy
   ```
2. Đảm bảo `~/.local/bin` có trong `PATH`:
   ```bash
   if ! echo "$PATH" | grep -q "$HOME/.local/bin"; then
     echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc
     source ~/.bashrc
   fi
   ```
3. Kiểm tra:
   ```bash
   agy --version
   ```

### 2.2. Đồng bộ Cấu hình `~/.gemini/`
Sao chép các tệp cấu hình mẫu từ thư mục `templates/gemini/`:

```bash
REPO_DIR="$HOME/3.Repo/setup-agy-and-bot-orca"

mkdir -p ~/.gemini/antigravity-cli ~/.gemini/config ~/.gemini/config/scripts

# 1. Cài đặt và Statusline
cp "$REPO_DIR/templates/gemini/settings.json" ~/.gemini/antigravity-cli/settings.json
cp "$REPO_DIR/templates/gemini/statusline.sh" ~/.gemini/antigravity-cli/statusline.sh
chmod +x ~/.gemini/antigravity-cli/statusline.sh

# 2. Quy tắc toàn cục cho Agent
cp "$REPO_DIR/templates/gemini/GEMINI.md" ~/.gemini/GEMINI.md

# 3. Hooks và Cấu hình MCP
cp "$REPO_DIR/templates/gemini/hooks.json" ~/.gemini/config/hooks.json
cp "$REPO_DIR/templates/gemini/mcp_config.json" ~/.gemini/config/mcp_config.json
```

---

## 3. Phần II: Cài đặt và Cấu hình Orca Platform & Bot Zip

### 3.1. Thiết lập Orca CLI Shim
Khi Orca IDE được khởi chạy dưới dạng AppImage trên Linux, binary thực thi thường nằm tại:
`~/.cache/orca/appimage/launcher/orca-ide`

Tạo CLI shim tại `~/.local/bin/orca` để điều khiển Orca qua terminal:
```bash
cat << 'EOF' > ~/.local/bin/orca
#!/usr/bin/env bash
if [ -x "$HOME/.cache/orca/appimage/launcher/orca-ide" ]; then
  exec "$HOME/.cache/orca/appimage/launcher/orca-ide" "$@"
elif command -v orca-ide >/dev/null 2>&1; then
  exec orca-ide "$@"
else
  echo "Lỗi: Không tìm thấy executable của Orca IDE." >&2
  exit 1
fi
EOF

chmod +x ~/.local/bin/orca
```

Kiểm tra kết nối CLI:
```bash
orca status || orca --version
```

### 3.2. Cấu hình Không gian Hoạt động của Bot Zip (`~/.orca/bots/zip-2/`)
Khởi tạo cấu trúc dữ liệu cho bot điều phối:

```bash
REPO_DIR="$HOME/3.Repo/setup-agy-and-bot-orca"
BOT_DIR="$HOME/.orca/bots/zip-2"

mkdir -p "$BOT_DIR/memory/journal" "$BOT_DIR/skills/pr-auto-orchestration"

# Sao chép tệp định danh và bản sắc của bot
cp "$REPO_DIR/templates/orca/bot/bot.json" "$BOT_DIR/bot.json"
cp "$REPO_DIR/templates/orca/bot/SOUL.md" "$BOT_DIR/SOUL.md"
cp "$REPO_DIR/templates/orca/bot/MEMORY.md" "$BOT_DIR/MEMORY.md"

# Sao chép SOP tự động hóa và Skill
cp "$REPO_DIR/templates/orca/bot/memory/orchestration-automation.md" "$BOT_DIR/memory/orchestration-automation.md"
cp "$REPO_DIR/templates/orca/bot/skills/pr-auto-orchestration/SKILL.md" "$BOT_DIR/skills/pr-auto-orchestration/SKILL.md"

# Khởi tạo tệp nhật ký tháng hiện tại
touch "$BOT_DIR/memory/journal/$(date +'%Y-%m').md"
```

---

## 4. Kiểm tra Hoạt động (Verification)
Chạy script kiểm tra chuyên biệt cho AGY và Orca:
```bash
bash "$REPO_DIR/scripts/check-health.sh"
```
Khi toàn bộ các mục về AGY và Orca báo `[PASS]`, hệ thống đã sẵn sàng hoạt động.

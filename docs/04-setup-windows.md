# Hướng dẫn Thiết lập AGY & Orca trên Windows (WSL2 & Native)

Trên Windows, môi trường chuẩn mực và ổn định nhất để vận hành **Antigravity (AGY)** và **Orca** là **WSL2 (Windows Subsystem for Linux)** với bản phân phối **Ubuntu 24.04 LTS**.

Tài liệu này tập trung hướng dẫn thiết lập AGY và Orca trong môi trường này.

---

## 1. Tối ưu Phần cứng WSL2 Cho AGY & Orca (`.wslconfig`)

AGY và Orca yêu cầu tài nguyên tính toán ổn định khi chạy nhiều phiên làm việc cùng lúc.
Trên Windows, tạo tệp `C:\Users\<Tên_User>\.wslconfig`:

```ini
[wsl2]
# Cấp phát RAM (khuyến nghị 8GB - 12GB)
memory=12GB

# Cấp phát số nhân CPU
processors=8

# Cấp dung lượng swap
swap=4GB

# Tự động giải phóng RAM khi rảnh rỗi
autoMemoryReclaim=gradual
```

Khởi động lại WSL:
```powershell
wsl --shutdown
```

---

## 2. Phần I: Thiết lập Antigravity (AGY) trong WSL2

Mở terminal Ubuntu trên Windows:

### 2.1. Cài đặt Binary `agy`
```bash
mkdir -p ~/.local/bin
cp /path/to/agy ~/.local/bin/agy
chmod +x ~/.local/bin/agy

if ! echo "$PATH" | grep -q "$HOME/.local/bin"; then
  echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc
  source ~/.bashrc
fi
```

### 2.2. Cấu hình Thư mục `~/.gemini/`
Sao chép cấu hình mẫu từ repository:
```bash
REPO_DIR="$HOME/3.Repo/setup-agy-and-bot-orca"

mkdir -p ~/.gemini/antigravity-cli ~/.gemini/config

cp "$REPO_DIR/templates/gemini/settings.json" ~/.gemini/antigravity-cli/settings.json
cp "$REPO_DIR/templates/gemini/statusline.sh" ~/.gemini/antigravity-cli/statusline.sh
chmod +x ~/.gemini/antigravity-cli/statusline.sh

cp "$REPO_DIR/templates/gemini/GEMINI.md" ~/.gemini/GEMINI.md
cp "$REPO_DIR/templates/gemini/hooks.json" ~/.gemini/config/hooks.json
cp "$REPO_DIR/templates/gemini/mcp_config.json" ~/.gemini/config/mcp_config.json
```

---

## 3. Phần II: Thiết lập Orca Platform & Bot Zip trong WSL2

### 3.1. Cấu hình Cầu nối Orca CLI Shim
Tùy thuộc vào việc Orca IDE được cài đặt trên Windows hay bên trong Linux:

```bash
cat << 'EOF' > ~/.local/bin/orca
#!/usr/bin/env bash
WIN_ORCA="/mnt/c/Users/$USER/AppData/Local/Programs/Orca/Orca.exe"
LINUX_ORCA="$HOME/.cache/orca/appimage/launcher/orca-ide"

if [ -f "$WIN_ORCA" ]; then
  exec "$WIN_ORCA" "$@"
elif [ -x "$LINUX_ORCA" ]; then
  exec "$LINUX_ORCA" "$@"
elif command -v orca-ide >/dev/null 2>&1; then
  exec orca-ide "$@"
else
  echo "Lỗi: Không tìm thấy executable của Orca IDE." >&2
  exit 1
fi
EOF

chmod +x ~/.local/bin/orca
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

---

## 4. Phần III: Hiển thị Statusline trên Windows Terminal

Để thanh statusline của AGY hiển thị trọn vẹn các biểu tượng Git và icon thư mục:
1. Cài đặt font **FiraCode Nerd Font** trên Windows.
2. Mở **Windows Terminal** -> `Settings` (Ctrl + ,) -> chọn Profile `Ubuntu-24.04` -> `Appearance` -> `Font face`: chọn **FiraCode Nerd Font**.

---

## 5. Kiểm tra Hoạt động (Verification)
Trong terminal WSL2:
```bash
bash "$REPO_DIR/scripts/check-health.sh"
```

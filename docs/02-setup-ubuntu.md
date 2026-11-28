# Hướng dẫn Cài đặt trên Ubuntu / Linux (Native)

Hướng dẫn này cung cấp quy trình từng bước thiết lập môi trường phát triển hoàn chỉnh cho **AGY** và **Orca Bot** trên hệ điều hành **Ubuntu 22.04 LTS / 24.04 LTS** (hoặc các bản phân phối Linux tương đương như Debian, Linux Mint, Pop!_OS).

---

## 1. Yêu cầu Hệ thống (System Requirements)

- **Hệ điều hành:** Ubuntu 22.04 LTS hoặc Ubuntu 24.04 LTS (64-bit x86_64 hoặc ARM64).
- **Phần cứng tối thiểu:** 4 vCPU, 8 GB RAM (Khuyến nghị: 16 GB RAM trở lên khi chạy Docker & đa agent).
- **Dung lượng ổ cứng trống:** Tối thiểu 20 GB SSD.
- **Quyền hạn:** Quyền quản trị `sudo`.

---

## 2. Bước 1: Cài đặt Dependencies Cơ bản của Hệ điều hành

Chạy lệnh cập nhật gói và cài đặt các công cụ nền tảng:

```bash
sudo apt update && sudo apt install -y \
  curl \
  wget \
  git \
  jq \
  build-essential \
  ca-certificates \
  gnupg \
  lsb-release \
  unzip \
  fontconfig \
  sqlite3 \
  libsqlite3-dev \
  ffmpeg
```

### Cài đặt Font chữ Nerd Fonts (Bắt buộc cho Statusline đẹp mắt)
Để hiển thị các biểu tượng thư mục, nhánh Git và ký tự đặc biệt trong statusline:

```bash
mkdir -p ~/.local/share/fonts
cd ~/.local/share/fonts
wget https://github.com/ryanoasis/nerd-fonts/releases/latest/download/FiraCode.zip
unzip -o FiraCode.zip
rm FiraCode.zip
fc-cache -fv
```
*Lưu ý:* Hãy đặt font chữ của Terminal client (GNOME Terminal, Alacritty, Kitty, Windows Terminal) thành **FiraCode Nerd Font**.

---

## 3. Bước 2: Cài đặt Node.js, Bun và Package Managers

### Cài đặt Node.js qua NVM (Node Version Manager)
Khuyến nghị sử dụng Node.js v24 (LTS):

```bash
# Cài đặt nvm
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.1/install.sh | bash

# Kích hoạt nvm vào shell hiện tại
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"

# Cài đặt và sử dụng Node 24
nvm install 24
nvm use 24
nvm alias default 24

# Kiểm tra
node -v
npm -v
```

### Cài đặt Bun Runtime
Bun cung cấp tốc độ thực thi script cực nhanh:

```bash
curl -fsSL https://bun.sh/install | bash
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"

# Thêm vào ~/.bashrc nếu chưa có
echo 'export BUN_INSTALL="$HOME/.bun"' >> ~/.bashrc
echo 'export PATH="$BUN_INSTALL/bin:$PATH"' >> ~/.bashrc
```

---

## 4. Bước 3: Cài đặt GitHub CLI (`gh`) và Xác thực

GitHub CLI là công cụ bắt buộc để Orca Bot và Worker quản lý PR, checks và issues:

```bash
(type -p wget >/dev/null || (sudo apt update && sudo apt-get install wget -y)) \
  && sudo mkdir -p -m 755 /etc/apt/keyrings \
  && wget -qO- https://cli.github.com/packages/githubcli-archive-keyring.gpg | sudo tee /etc/apt/keyrings/githubcli-archive-keyring.gpg > /dev/null \
  && sudo chmod go+r /etc/apt/keyrings/githubcli-archive-keyring.gpg \
  && echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" | sudo tee /etc/apt/sources.list.d/github-cli.list > /dev/null \
  && sudo apt update \
  && sudo apt install gh -y
```

### Đăng nhập GitHub:
```bash
gh auth login
```
*Chọn `GitHub.com` -> `SSH` hoặc `HTTPS` -> Đăng nhập qua trình duyệt web.*

---

## 5. Bước 4: Thiết lập Antigravity (AGY CLI)

### 5.1. Cài đặt Binary `agy`
Nếu bạn đã có binary `agy` được cấp phép:

```bash
mkdir -p ~/.local/bin
# Sao chép binary vào ~/.local/bin/agy
cp /path/to/agy ~/.local/bin/agy
chmod +x ~/.local/bin/agy

# Đảm bảo ~/.local/bin nằm trong PATH
if ! echo "$PATH" | grep -q "$HOME/.local/bin"; then
  echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc
  export PATH="$HOME/.local/bin:$PATH"
fi
```

### 5.2. Cấu hình Thư mục `~/.gemini/`
Sao chép toàn bộ template cấu hình từ repository này:

```bash
REPO_DIR="$HOME/3.Repo/setup-agy-and-bot-orca"

mkdir -p ~/.gemini/antigravity-cli ~/.gemini/config ~/.gemini/config/scripts

# 1. Cấu hình Settings và Statusline
cp "$REPO_DIR/templates/gemini/settings.json" ~/.gemini/antigravity-cli/settings.json
cp "$REPO_DIR/templates/gemini/statusline.sh" ~/.gemini/antigravity-cli/statusline.sh
chmod +x ~/.gemini/antigravity-cli/statusline.sh

# 2. Quy tắc toàn cục GEMINI.md
cp "$REPO_DIR/templates/gemini/GEMINI.md" ~/.gemini/GEMINI.md

# 3. Hooks và MCP Config
cp "$REPO_DIR/templates/gemini/hooks.json" ~/.gemini/config/hooks.json
cp "$REPO_DIR/templates/gemini/mcp_config.json" ~/.gemini/config/mcp_config.json
```

---

## 6. Bước 5: Cài đặt Orca IDE và Thiết lập CLI Shim

### 6.1. Cài đặt Orca
Tải bản cài đặt Orca AppImage hoặc cài đặt thông qua installer chính thức của Orca.
Khi Orca chạy, binary lõi thường nằm tại:
`~/.cache/orca/appimage/launcher/orca-ide`

### 6.2. Cấu hình `orca` CLI Shim
Để terminal có thể gọi lệnh `orca` trực tiếp:

```bash
mkdir -p ~/.local/bin
cat << 'EOF' > ~/.local/bin/orca
#!/usr/bin/env bash
if [ -x "$HOME/.cache/orca/appimage/launcher/orca-ide" ]; then
  exec "$HOME/.cache/orca/appimage/launcher/orca-ide" "$@"
elif command -v orca-ide >/dev/null 2>&1; then
  exec orca-ide "$@"
else
  echo "Error: Orca executable not found. Please launch Orca IDE first." >&2
  exit 1
fi
EOF

chmod +x ~/.local/bin/orca
```

Kiểm tra:
```bash
orca --version || orca status
```

---

## 7. Bước 6: Cấu hình Bot Zip (`~/.orca/bots/zip-2/`)

Tạo không gian hoạt động của bot điều phối Zip:

```bash
REPO_DIR="$HOME/3.Repo/setup-agy-and-bot-orca"
BOT_DIR="$HOME/.orca/bots/zip-2"

mkdir -p "$BOT_DIR/memory/journal" "$BOT_DIR/skills/pr-auto-orchestration"

# Sao chép các tệp cấu hình cốt lõi của bot
cp "$REPO_DIR/templates/orca/bot/bot.json" "$BOT_DIR/bot.json"
cp "$REPO_DIR/templates/orca/bot/SOUL.md" "$BOT_DIR/SOUL.md"
cp "$REPO_DIR/templates/orca/bot/MEMORY.md" "$BOT_DIR/MEMORY.md"
cp "$REPO_DIR/templates/orca/bot/memory/orchestration-automation.md" "$BOT_DIR/memory/orchestration-automation.md"
cp "$REPO_DIR/templates/orca/bot/skills/pr-auto-orchestration/SKILL.md" "$BOT_DIR/skills/pr-auto-orchestration/SKILL.md"

# Khởi tạo nhật ký tháng hiện tại nếu chưa có
CURRENT_MONTH=$(date +"%Y-%m")
touch "$BOT_DIR/memory/journal/$CURRENT_MONTH.md"
```

---

## 8. Bước 7: Cài đặt Tooling Bổ trợ (`ctx7`, `backlog`)

```bash
# 1. Cài đặt Context7 CLI toàn cục hoặc kiểm tra npx
npx ctx7@latest --help

# 2. Cài đặt Backlog CLI (v1.57.4)
npm install -g backlog.md@1.57.4 || npx backlog.md@1.57.4 --help
```

---

## 9. Kiểm tra Tổng thể (Verification Checklist)

Chạy script kiểm tra trạng thái toàn diện:

```bash
bash "$REPO_DIR/scripts/check-health.sh"
```

Nếu tất cả các mục báo `[OK]`, hệ thống Ubuntu của bạn đã sẵn sàng 100%!

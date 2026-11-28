# Hướng dẫn Cài đặt trên macOS (Apple Silicon & Intel)

Hướng dẫn này cung cấp quy trình thiết lập môi trường hoàn chỉnh cho **AGY** và **Orca Bot** trên hệ điều hành **macOS (Sonoma 14+ / Sequoia 15+)**, tối ưu hóa cho cả chip Apple Silicon (M1/M2/M3/M4) và chip Intel.

---

## 1. Yêu cầu Hệ thống & Quyền hạn

- **Hệ điều hành:** macOS Sonoma (14.0+) hoặc mới hơn.
- **Kiến trúc:** Apple Silicon (arm64) hoặc Intel (x86_64).
- **Quyền hạn hệ thống:**
  - Cấp quyền **Full Disk Access** và **Accessibility** cho Terminal (iTerm2 / Ghostty / Terminal.app) và Orca trong `System Settings -> Privacy & Security`.

---

## 2. Bước 1: Cài đặt Homebrew và Công cụ Dòng lệnh Xcode

Mở Terminal và cài đặt Xcode Command Line Tools:
```bash
xcode-select --install
```

Cài đặt Homebrew (nếu chưa có):
```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Kích hoạt brew vào shell zsh
if [[ $(uname -m) == 'arm64' ]]; then
  echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> ~/.zprofile
  eval "$(/opt/homebrew/bin/brew shellenv)"
else
  echo 'eval "$(/usr/local/bin/brew shellenv)"' >> ~/.zprofile
  eval "$(/usr/local/bin/brew shellenv)"
fi
```

Cài đặt các gói tiện ích thiết yếu:
```bash
brew install git gh jq wget curl sqlite ffmpeg
```

### Cài đặt Nerd Fonts trên macOS
```bash
brew install --cask font-fira-code-nerd-font
```
*Lưu ý:* Mở cài đặt Terminal/iTerm2 -> Profiles -> Text -> Đổi Font thành `FiraCode Nerd Font`.

---

## 3. Bước 2: Cài đặt Node.js và Bun trên macOS

### Node.js qua NVM
```bash
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.1/install.sh | bash

# Thêm nvm vào ~/.zshrc
cat << 'EOF' >> ~/.zshrc
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"
EOF

source ~/.zshrc
nvm install 24
nvm use 24
nvm alias default 24
```

### Bun Runtime
```bash
curl -fsSL https://bun.sh/install | bash
echo 'export BUN_INSTALL="$HOME/.bun"' >> ~/.zshrc
echo 'export PATH="$BUN_INSTALL/bin:$PATH"' >> ~/.zshrc
source ~/.zshrc
```

---

## 4. Bước 3: Đăng nhập GitHub CLI (`gh`)

```bash
gh auth login
```
Làm theo hướng dẫn trên terminal để ủy quyền SSH/HTTPS.

---

## 5. Bước 4: Thiết lập Antigravity (AGY CLI) trên macOS

### 5.1. Cài đặt Binary `agy`
```bash
mkdir -p ~/.local/bin
# Sao chép binary agy phiên bản macOS
cp /path/to/agy-macos ~/.local/bin/agy
chmod +x ~/.local/bin/agy

# Thêm ~/.local/bin vào PATH trong ~/.zshrc
if ! grep -q '\$HOME/\.local/bin' ~/.zshrc; then
  echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.zshrc
fi
source ~/.zshrc
```

### 5.2. Cấu hình Thư mục `~/.gemini/`
```bash
REPO_DIR="$HOME/3.Repo/setup-agy-and-bot-orca"

mkdir -p ~/.gemini/antigravity-cli ~/.gemini/config ~/.gemini/config/scripts

# Copy Settings, Statusline và Rules
cp "$REPO_DIR/templates/gemini/settings.json" ~/.gemini/antigravity-cli/settings.json
cp "$REPO_DIR/templates/gemini/statusline.sh" ~/.gemini/antigravity-cli/statusline.sh
chmod +x ~/.gemini/antigravity-cli/statusline.sh

cp "$REPO_DIR/templates/gemini/GEMINI.md" ~/.gemini/GEMINI.md
cp "$REPO_DIR/templates/gemini/hooks.json" ~/.gemini/config/hooks.json
cp "$REPO_DIR/templates/gemini/mcp_config.json" ~/.gemini/config/mcp_config.json
```

---

## 6. Bước 5: Cài đặt Orca macOS và CLI Shim

### 6.1. Cài đặt Orca.app
Kéo thả `Orca.app` vào thư mục `/Applications`.

### 6.2. Tạo Shim `orca` trên macOS
Binary chạy dòng lệnh của Orca trên macOS thường nằm bên trong bundle ứng dụng:
`/Applications/Orca.app/Contents/MacOS/orca` hoặc `orca-ide`.

Tạo shim thực thi:
```bash
mkdir -p ~/.local/bin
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
  echo "Error: Orca application not found in /Applications. Please install Orca.app." >&2
  exit 1
fi
EOF

chmod +x ~/.local/bin/orca
```

---

## 7. Bước 6: Thiết lập Bot Zip trên macOS

```bash
REPO_DIR="$HOME/3.Repo/setup-agy-and-bot-orca"
BOT_DIR="$HOME/.orca/bots/zip-2"

mkdir -p "$BOT_DIR/memory/journal" "$BOT_DIR/skills/pr-auto-orchestration"

cp "$REPO_DIR/templates/orca/bot/bot.json" "$BOT_DIR/bot.json"
cp "$REPO_DIR/templates/orca/bot/SOUL.md" "$BOT_DIR/SOUL.md"
cp "$REPO_DIR/templates/orca/bot/MEMORY.md" "$BOT_DIR/MEMORY.md"
cp "$REPO_DIR/templates/orca/bot/memory/orchestration-automation.md" "$BOT_DIR/memory/orchestration-automation.md"
cp "$REPO_DIR/templates/orca/bot/skills/pr-auto-orchestration/SKILL.md" "$BOT_DIR/skills/pr-auto-orchestration/SKILL.md"

CURRENT_MONTH=$(date +"%Y-%m")
touch "$BOT_DIR/memory/journal/$CURRENT_MONTH.md"
```

---

## 8. Bước 7: Phân Quyền Bảo Mật macOS (Cực kỳ quan trọng)

Do cơ chế SIP (System Integrity Protection) và TCC của macOS:
1. Mở **System Settings** -> **Privacy & Security**.
2. Chọn **Full Disk Access**:
   - Thêm Terminal của bạn (iTerm, Ghostty, Terminal).
   - Thêm `/Applications/Orca.app`.
3. Chọn **Accessibility**:
   - Bật quyền cho Terminal và Orca (cần thiết cho các thao tác điều khiển cửa sổ và gửi phím).

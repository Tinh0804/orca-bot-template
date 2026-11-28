# Hướng dẫn Cài đặt trên Windows (WSL2 & Native)

Trên Windows 10/11, giải pháp chuẩn mực, ổn định và đạt hiệu năng cao nhất 100% để chạy **AGY** và **Orca Bot** là sử dụng **WSL2 (Windows Subsystem for Linux)** với bản phân phối **Ubuntu 24.04 LTS**.

Tài liệu này hướng dẫn chi tiết cách cấu hình WSL2 tối ưu phần cứng, tích hợp giao diện Windows Terminal và cách đồng bộ hóa với Orca.

---

## 1. So sánh: WSL2 vs Windows Native

| Tiêu chí | WSL2 (Ubuntu 24.04) [KHUYẾN NGHỊ] | Windows Native (PowerShell / CMD) |
| :--- | :--- | :--- |
| **Tính tương thích POSIX** | **100%** (Bash, ELF binary, POSIX signals) | Kém (Cần Git Bash, MSYS2 hoặc Cygwin) |
| **I/O Filesystem** | Cực nhanh trên vùng nhớ Linux (`~/*`) | Rất chậm khi theo dõi file watcher qua NTFS |
| **AGY & Orca Shim** | Chạy native script shell, statusline ANSI chuẩn | Gặp lỗi hiển thị màu, lỗi ngắt tiến trình |
| **Docker & SQLite WAL** | Hỗ trợ trọn vẹn, hiệu năng cao | Dễ gặp lock file database SQLite trên Windows |

> [!IMPORTANT]
> **Khuyến nghị tuyệt đối:** Hãy cài đặt và vận hành toàn bộ mã nguồn, AGY và Bot trong môi trường WSL2. Không lưu trữ mã nguồn trong `/mnt/c/` vì cơ chế translation 9P giữa Linux và Windows sẽ làm giảm tốc độ I/O tới 5–10 lần.

---

## 2. Bước 1: Kích hoạt WSL2 và Cài đặt Ubuntu 24.04

Mở PowerShell với quyền **Administrator** trên Windows:

```powershell
# Kích hoạt WSL và cài đặt bản phân phối Ubuntu mới nhất
wsl --install -d Ubuntu-24.04

# Đặt WSL phiên bản 2 làm mặc định
wsl --set-default-version 2
```

Khởi động lại máy tính nếu Windows yêu cầu.

---

## 3. Bước 2: Tối ưu Cấu hình Phần cứng trong `.wslconfig`

Trên Windows, tạo hoặc mở file cấu hình `C:\Users\<Tên_Người_Dùng>\.wslconfig`:

```ini
[wsl2]
# Cấp phát tối đa 75% dung lượng RAM của máy (Ví dụ máy 16GB thì cấp 12GB)
memory=12GB

# Cấp phát số nhân CPU (Ví dụ 6 hoặc 8 cores)
processors=8

# Dung lượng Swap trên ổ cứng SSD
swap=4GB

# Tự động giải phóng RAM khi không sử dụng
autoMemoryReclaim=gradual

# Bật tăng tốc mạng
networkingMode=mirrored
dnsTunneling=true
firewall=true
autoProxy=true
```

Khởi động lại WSL để áp dụng cấu hình:
```powershell
wsl --shutdown
```

---

## 4. Bước 3: Cài đặt Windows Terminal & Cấu hình Nerd Fonts

1. Cài đặt **Windows Terminal** từ Microsoft Store (nếu chưa có).
2. Tải và cài đặt font **FiraCode Nerd Font**:
   - Truy cập: `https://github.com/ryanoasis/nerd-fonts/releases/latest/download/FiraCode.zip`
   - Giải nén, click chuột phải vào các file `.ttf` và chọn **Install for all users**.
3. Mở Windows Terminal -> `Settings` (Ctrl + ,) -> Chọn profile `Ubuntu-24.04` -> `Appearance` -> `Font face`: chọn **FiraCode Nerd Font**.

---

## 5. Bước 4: Thiết lập Môi trường bên trong WSL2

Mở terminal `Ubuntu-24.04` trên Windows và chạy các lệnh thiết lập tương tự Ubuntu Native:

### 5.1. Cài đặt Git & Chống lỗi CRLF
```bash
# Thiết lập Git không tự chuyển đổi sang CRLF của Windows
git config --global core.autocrlf false
git config --global core.eol lf
```

### 5.2. Cài đặt Dependencies & Nền tảng
```bash
sudo apt update && sudo apt install -y curl wget git jq build-essential ca-certificates unzip sqlite3 ffmpeg

# Cài đặt NVM & Node 24
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.1/install.sh | bash
source ~/.bashrc
nvm install 24 && nvm use 24 && nvm alias default 24

# Cài đặt Bun
curl -fsSL https://bun.sh/install | bash
source ~/.bashrc

# Cài đặt GitHub CLI
type -p curl >/dev/null || (sudo apt update && sudo apt install curl -y)
curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg | sudo dd of=/usr/share/keyrings/githubcli-archive-keyring.gpg
sudo chmod go+r /usr/share/keyrings/githubcli-archive-keyring.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" | sudo tee /etc/apt/sources.list.d/github-cli.list > /dev/null
sudo apt update && sudo apt install gh -y
gh auth login
```

---

## 6. Bước 5: Cài đặt AGY và Orca Bot trong WSL2

### 6.1. Cài đặt Binary AGY
Đặt binary Linux của `agy` vào `~/.local/bin/agy`:
```bash
mkdir -p ~/.local/bin
cp /path/to/agy ~/.local/bin/agy
chmod +x ~/.local/bin/agy
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc
source ~/.bashrc
```

### 6.2. Cấu hình Template từ Repo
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

### 6.3. Cấu hình Orca Bot Zip
```bash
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

## 7. Bước 6: Cầu nối Orca GUI (Windows) sang WSL2

Nếu bạn cài đặt ứng dụng Orca IDE trên Windows (Native `.exe`), bạn có thể gọi Orca từ bên trong WSL2 thông qua shim:

```bash
mkdir -p ~/.local/bin
cat << 'EOF' > ~/.local/bin/orca
#!/usr/bin/env bash
# Kiểm tra nếu có binary orca trong Windows
WIN_ORCA="/mnt/c/Users/$USER/AppData/Local/Programs/Orca/Orca.exe"
if [ -f "$WIN_ORCA" ]; then
  exec "$WIN_ORCA" "$@"
elif [ -x "$HOME/.cache/orca/appimage/launcher/orca-ide" ]; then
  exec "$HOME/.cache/orca/appimage/launcher/orca-ide" "$@"
else
  echo "Orca executable not found. Please ensure Orca is installed on Windows or WSL." >&2
  exit 1
fi
EOF

chmod +x ~/.local/bin/orca
```

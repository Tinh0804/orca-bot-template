# 🚀 Hướng Dẫn Thiết Lập Toàn Diện AGY & Orca Bot (Zip)

[![OS Support](https://img.shields.io/badge/OS-Ubuntu%20%7C%20macOS%20%7C%20Windows%20WSL2-blue)](README.md)
[![Agent](https://img.shields.io/badge/Agent-Antigravity%20(AGY)-purple)](docs/05-antigravity-deep-dive.md)
[![Bot](https://img.shields.io/badge/Orchestrator-Orca%20Bot%20(Zip)-green)](docs/06-orca-bot-deep-dive.md)
[![License](https://img.shields.io/badge/License-MIT-brightgreen)](README.md)

Kho lưu trữ mã nguồn và tài liệu hướng dẫn chuẩn hóa từng bước để thiết lập toàn bộ môi trường phát triển tự động hóa cao cấp kết hợp giữa **Antigravity (AGY)** và **Orca Bot (Zip)** trên 3 hệ điều hành: **Ubuntu / Linux**, **macOS**, và **Windows (WSL2)**.

---

## 📑 Mục lục Tài liệu

1. [Kiến trúc Tổng thể Hệ thống](docs/01-overview-architecture.md)
2. [Hướng dẫn Cài đặt trên Ubuntu / Linux](docs/02-setup-ubuntu.md)
3. [Hướng dẫn Cài đặt trên macOS](docs/03-setup-macos.md)
4. [Hướng dẫn Cài đặt trên Windows (WSL2 & Native)](docs/04-setup-windows.md)
5. [Phân tích Chuyên sâu Antigravity (AGY)](docs/05-antigravity-deep-dive.md)
6. [Phân tích Chuyên sâu Orca Bot (Zip)](docs/06-orca-bot-deep-dive.md)
7. [Hệ sinh thái Tooling Tích hợp (Context7, Backlog.md, MCP)](docs/07-integrated-tooling.md)
8. [Tối ưu Hóa Quota AI & Vòng đời Phiên Chat](docs/08-quota-and-best-practices.md)

---

## ⚡ Cài đặt Nhanh trong 5 Phút (Quick Start)

### Trên Ubuntu / Linux / WSL2:
```bash
# 1. Clone repository
git clone https://github.com/manhhuy140805/setup-agy-and-bot-orca.git ~/3.Repo/setup-agy-and-bot-orca
cd ~/3.Repo/setup-agy-and-bot-orca

# 2. Chạy script cài đặt tự động
bash scripts/install-ubuntu.sh

# 3. Nạp lại cấu hình shell
source ~/.bashrc

# 4. Kiểm tra sức khỏe toàn hệ thống
bash scripts/check-health.sh
```

### Trên macOS (Apple Silicon & Intel):
```bash
# 1. Clone repository
git clone https://github.com/manhhuy140805/setup-agy-and-bot-orca.git ~/3.Repo/setup-agy-and-bot-orca
cd ~/3.Repo/setup-agy-and-bot-orca

# 2. Chạy script cài đặt macOS
bash scripts/install-macos.sh

# 3. Nạp lại cấu hình zsh
source ~/.zshrc

# 4. Kiểm tra sức khỏe hệ thống
bash scripts/check-health.sh
```

### Trên Windows (PowerShell Administrator):
```powershell
# Chạy script chuẩn bị WSL2 và tạo .wslconfig tối ưu
.\scripts\install-windows.ps1
```
*Sau khi cài đặt WSL2 Ubuntu-24.04, mở terminal Ubuntu và thực hiện theo hướng dẫn Ubuntu ở trên.*

---

## 🏛️ Sơ đồ Kiến trúc & Phối hợp Hoạt động

```mermaid
flowchart TD
    subgraph Host["Môi trường Máy tính (Host OS: Linux / macOS / WSL2)"]
        Dev["Lập trình viên"]
        
        subgraph OrcaBotPlatform["Orca Bot: Zip (Điều phối viên cấp cao)"]
            Zip["Zip Bot Engine (Antigravity Core)"]
            ZipMem["Bộ nhớ dài hạn (MEMORY.md + journal/)"]
            ZipSOP["SOP Tự động hóa (orchestration-automation.md)"]
            ZipSkill["Kỹ năng PR Auto-Orchestration"]
        end

        subgraph AGYWorker["Terminal Worker (AGY CLI Engine)"]
            AGY["Antigravity CLI (agy)"]
            Statusline["Dynamic Powerline (statusline.sh)"]
            Rules["Quy tắc toàn cục (GEMINI.md)"]
            Hooks["Lifecycle Hooks & MCP"]
        end

        subgraph Toolchain["Công cụ Tích hợp"]
            Ctx7["Context7 CLI (ctx7)"]
            Backlog["Backlog.md (v1.57.4)"]
            GH["GitHub CLI (gh)"]
        end
    end

    subgraph GitHubCloud["GitHub Repository & CI Pipeline"]
        PR["Pull Requests"]
        CI["GitHub Actions CI (3/3 Checks)"]
        BotReview["Auto-Reviewer Bot"]
    end

    Dev -->|Giao task| Zip
    Zip -->|Quản lý Item & Dispatch| AGY
    AGY -->|Tra cứu tài liệu| Ctx7
    AGY -->|Cập nhật task board| Backlog
    AGY -->|Code, Test, Push PR| GH
    GH --> PR
    PR --> CI
    PR --> BotReview
    BotReview -->|Verdict LGTM| Zip
    CI -->|Checks Green| Zip
    Zip -->|Auto Squash-Merge| PR
```

---

## 📂 Cấu trúc Thư mục Repository

```
setup-agy-and-bot-orca/
├── README.md                          # Tài liệu tổng quan & hướng dẫn nhanh
├── docs/                              # Tài liệu kỹ thuật chi tiết
│   ├── 01-overview-architecture.md    # Sơ đồ kiến trúc & luồng hoạt động
│   ├── 02-setup-ubuntu.md             # Hướng dẫn chi tiết Ubuntu / Debian
│   ├── 03-setup-macos.md              # Hướng dẫn chi tiết macOS
│   ├── 04-setup-windows.md            # Hướng dẫn chi tiết Windows WSL2
│   ├── 05-antigravity-deep-dive.md    # Phân tích settings, statusline, hooks
│   ├── 06-orca-bot-deep-dive.md       # Phân tích bot Zip, SOP review, memory
│   ├── 07-integrated-tooling.md       # Hướng dẫn ctx7, backlog.md, MCP
│   └── 08-quota-and-best-practices.md # 4 giải pháp tối ưu 80% Quota token
├── templates/                         # Bộ file cấu hình mẫu sẵn dùng
│   ├── gemini/                        # Cấu hình Antigravity (~/.gemini/)
│   │   ├── GEMINI.md                  # Bộ quy tắc vàng (Rules)
│   │   ├── hooks.json                 # Lifecycle hook triggers
│   │   ├── mcp_config.json            # Model Context Protocol servers
│   │   ├── settings.json              # Runtime permissions, model config
│   │   └── statusline.sh              # Custom powerline statusline script
│   └── orca/                          # Cấu hình Orca Bot (~/.orca/)
│       ├── linux-orca-cli-shim/orca   # CLI Shim điều khiển Orca
│       └── bot/                       # Môi trường hoạt động của Zip
│           ├── bot.json               # Định danh bot
│           ├── SOUL.md                # Bản sắc & phong cách làm việc
│           ├── MEMORY.md              # Bộ nhớ cốt lõi
│           ├── memory/
│           │   └── orchestration-automation.md # SOP điều phối chuẩn
│           └── skills/
│               └── pr-auto-orchestration/SKILL.md # Skill xử lý PR tự động
└── scripts/                           # Bộ script cài đặt và chẩn đoán
    ├── check-health.sh                # Script kiểm tra 19 tiêu chí hệ thống
    ├── install-ubuntu.sh              # Cài đặt tự động 1-click cho Ubuntu
    ├── install-macos.sh               # Cài đặt tự động 1-click cho macOS
    └── install-windows.ps1            # Cấu hình môi trường WSL2 cho Windows
```

---

## 🎯 Điểm Nổi bật & Giá trị Kỹ thuật

1. **Hiển thị Statusline Động (Powerline):**
   Thanh trạng thái dưới đáy terminal hiển thị Workspace, nhánh Git, số file thêm/sửa/xóa (`+A ~M -D`) và phần trăm sử dụng context window theo thời gian thực với màu sắc cảnh báo thông minh.
2. **Quy trình Vòng lặp Review Nghiêm ngặt (Strict Review Loop):**
   Bot điều phối tự động kiểm tra đủ 3 điều kiện:
   - Bot Review hoàn tất với kết luận chính thức `[LGTM]`.
   - 0 unresolved review threads.
   - 100% CI checks xanh (`SUCCESS`).
   Khi thỏa mãn, hệ thống tự động squash-merge vào nhánh `main` và dispatch task tiếp theo mà không cần người dùng can thiệp thủ công.
3. **Tiết kiệm 80% Quota AI Token:**
   Áp dụng đồng bộ 4 giải pháp:
   - Worker tự làm chủ vòng đời PR.
   - Cô lập các watcher vào phiên độc lập (`--chat new`).
   - Giám sát siêu nhẹ qua `gh pr view --json` (thay vì in toàn bộ màn hình terminal).
   - Tự động nén context qua `/compact` và reset phiên với `orca bot new-chat`.

---

## 📄 Bản quyền & Tác giả
- Thiết lập và tối ưu hóa bởi: **Trần Đinh Mạnh Huy** ([@manhhuy1408](https://github.com/manhhuy140805))
- Bản quyền thuộc về tác giả, mở mã nguồn theo chuẩn MIT.

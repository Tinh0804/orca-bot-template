# 🚀 Hướng Dẫn Thiết Lập Antigravity (AGY) & Orca Platform

[![OS Support](https://img.shields.io/badge/OS-Ubuntu%20%7C%20macOS%20%7C%20Windows%20WSL2-blue)](README.md)
[![Agent](https://img.shields.io/badge/Agent-Antigravity%20(AGY)-purple)](docs/05-antigravity-deep-dive.md)
[![Bot](https://img.shields.io/badge/Orchestrator-Orca%20Bot%20(Zip)-green)](docs/06-orca-bot-deep-dive.md)
[![License](https://img.shields.io/badge/License-MIT-brightgreen)](README.md)

Kho lưu trữ tài liệu kỹ thuật và bộ cấu hình mẫu chuẩn hóa tập trung **100% vào Antigravity (AGY)** và **Orca Platform (Orca Bot Zip)**, hỗ trợ đầy đủ trên 3 hệ điều hành: **Ubuntu / Linux**, **macOS**, và **Windows (WSL2)**.

---

## 📑 Mục lục Tài liệu

1. [Kiến trúc Tổng thể Hệ thống AGY & Orca](docs/01-overview-architecture.md)
2. [Hướng dẫn Cài đặt & Cấu hình trên Ubuntu / Linux](docs/02-setup-ubuntu.md)
3. [Hướng dẫn Cài đặt & Cấu hình trên macOS](docs/03-setup-macos.md)
4. [Hướng dẫn Cài đặt & Cấu hình trên Windows (WSL2)](docs/04-setup-windows.md)
5. [Phân tích Chuyên sâu Antigravity (Settings, Statusline, Hooks, MCP)](docs/05-antigravity-deep-dive.md)
6. [Phân tích Chuyên sâu Orca Platform & Bot Zip](docs/06-orca-bot-deep-dive.md)
7. [Tối ưu Hóa Quota AI & Vòng đời Phiên Chat (Tiết kiệm 80% Token)](docs/07-quota-and-best-practices.md)
8. [Mẫu Spec Ticket Chuẩn Điều Phối (Task Spec Template)](templates/spec-ticket/task-spec-template.md) *(kèm [Ví dụ thực tế](templates/spec-ticket/sample-task-spec.md))*

---

## ⚡ Cài đặt Nhanh Cấu hình AGY & Orca

### 1. Trên Ubuntu / Linux / WSL2:
```bash
git clone https://github.com/manhhuy140805/setup-agy-and-bot-orca.git
cd setup-agy-and-bot-orca

# Chạy script cấu hình AGY và Orca
bash scripts/install-ubuntu.sh

# Kiểm tra sức khỏe toàn hệ thống
bash scripts/check-health.sh
```

### 2. Trên macOS:
```bash
git clone https://github.com/manhhuy140805/setup-agy-and-bot-orca.git
cd setup-agy-and-bot-orca

# Chạy script cấu hình trên macOS
bash scripts/install-macos.sh

# Kiểm tra sức khỏe
bash scripts/check-health.sh
```

### 3. Trên Windows:
```powershell
# Chạy script PowerShell để tạo cấu hình tối ưu .wslconfig
.\scripts\install-windows.ps1
```
*Sau đó mở terminal Ubuntu trong WSL2 và chạy `bash scripts/install-ubuntu.sh`.*

---

## 🏛️ Sơ đồ Tương tác Cốt lõi giữa AGY và Orca

```mermaid
flowchart TD
    subgraph OrcaBotPlatform["Orca Platform & Coordinator Bot (Zip)"]
        OrcaShim["Orca CLI Shim (~/.local/bin/orca)"]
        Zip["Zip Bot (~/.orca/bots/zip-2/)"]
        ZipMem["Bộ nhớ (MEMORY.md + journal/)"]
        ZipSOP["SOP Tự động hóa (orchestration-automation.md)"]
        ZipSkill["Skill PR Auto-Orchestration"]
    end

    subgraph AGYWorker["Terminal Worker (AGY CLI Engine)"]
        AGY["Antigravity CLI (agy)"]
        Statusline["Dynamic Powerline (statusline.sh)"]
        Rules["Quy tắc toàn cục (GEMINI.md)"]
        Hooks["Lifecycle Hooks (hooks.json)"]
        MCP["Cấu hình MCP (mcp_config.json)"]
    end

    subgraph GitHubPipeline["GitHub CI & Review Loop"]
        PR["Pull Request"]
        CI["GitHub Actions CI (3/3 Checks)"]
        Reviewer["Bot Review ([LGTM])"]
    end

    Zip -->|1. Dispatch spec qua orca terminal send| AGY
    AGY -->|2. Lập trình & Mở PR qua gh pr create| PR
    Zip -->|3. Gắn event watcher qua orca automations watch-pr| PR
    PR --> CI
    PR --> Reviewer
    Reviewer -->|4. Nộp kết luận review| Zip
    CI -->|4. Checks pass| Zip
    Zip -->|5. Tự động squash-merge vào main| PR
```

---

## 📂 Cấu trúc Thư mục Repository

```
setup-agy-and-bot-orca/
├── README.md                          # Hướng dẫn tổng quan & cài đặt nhanh
├── docs/                              # Tài liệu kỹ thuật chi tiết AGY & Orca
│   ├── 01-overview-architecture.md    # Sơ đồ kiến trúc & luồng tương tác AGY - Orca
│   ├── 02-setup-ubuntu.md             # Hướng dẫn cấu hình Ubuntu / Linux
│   ├── 03-setup-macos.md              # Hướng dẫn cấu hình macOS & phân quyền TCC
│   ├── 04-setup-windows.md            # Hướng dẫn cấu hình Windows WSL2 & .wslconfig
│   ├── 05-antigravity-deep-dive.md    # Phân tích settings.json, statusline, hooks, MCP
│   ├── 06-orca-bot-deep-dive.md       # Phân tích Bot Zip, SOP điều phối, Strict Review Loop
│   └── 07-quota-and-best-practices.md # 4 giải pháp tiết kiệm 80% Quota AI
├── templates/                         # File cấu hình mẫu từ hệ thống thực tế
│   ├── gemini/                        # Cấu hình Antigravity (~/.gemini/)
│   │   ├── GEMINI.md                  # Bộ quy tắc cốt lõi của Agent
│   │   ├── hooks.json                 # Lifecycle hook triggers (PreInvocation, Stop, v.v.)
│   │   ├── mcp_config.json            # Model Context Protocol servers
│   │   ├── settings.json              # Model, permissions allow list, dark theme
│   │   └── statusline.sh              # Script hiển thị thanh trạng thái Powerline động
│   └── orca/                          # Cấu hình Orca & Bot (~/.orca/)
│       ├── linux-orca-cli-shim/orca   # CLI Shim điều khiển Orca
│       └── bot/                       # Cấu hình không gian hoạt động của Bot Zip
│           ├── bot.json               # Định danh bot (agent: antigravity)
│           ├── SOUL.md                # Triết lý làm việc của bot
│           ├── MEMORY.md              # Bộ nhớ bất biến & quy tắc tài nguyên
│           ├── memory/
│           │   └── orchestration-automation.md # SOP điều phối chuẩn
│           └── skills/
│               └── pr-auto-orchestration/SKILL.md # Skill xử lý PR và auto squash-merge
│   └── spec-ticket/                   # Mẫu mô tả task chuẩn hóa cho Worker
│       ├── task-spec-template.md      # Template 8 mục chi tiết (TDD, DoD, Scope)
│       └── sample-task-spec.md        # Ví dụ thực tế mẫu (M10-T04 TTS Router)
└── scripts/                           # Script thiết lập tự động & kiểm tra
    ├── check-health.sh                # Kiểm tra 14 tiêu chí chuẩn hóa của AGY & Orca
    ├── install-ubuntu.sh              # Cài đặt tự động cấu hình trên Ubuntu
    ├── install-macos.sh               # Cài đặt tự động cấu hình trên macOS
    └── install-windows.ps1            # Cấu hình .wslconfig trên Windows
```

---

## 🎯 Giá trị Kỹ thuật Nổi bật

1. **Tập trung Tuyệt đối vào AGY & Orca:**
   Toàn bộ hướng dẫn và cấu hình chỉ phục vụ việc vận hành trơn tru giữa Antigravity CLI và Orca Platform, loại bỏ toàn bộ các bước cài đặt phần mềm bên ngoài không liên quan.
2. **Statusline Động Độc quyền của AGY:**
   Hiển thị thư mục, nhánh Git, biến động file (`+A ~M -D`) và mức tiêu thụ context window theo thời gian thực.
3. **Quy trình Tự động hóa Event-Driven:**
   Điều phối đa agent thông minh, tự động theo dõi PR qua `watch-pr` và auto squash-merge khi CI xanh và đạt Bot Review `[LGTM]`.
4. **Tiết kiệm 80% Quota AI:**
   Áp dụng các giải pháp kiểm tra siêu nhẹ (`gh pr view --json`), cô lập watcher vào `--chat new` và cơ chế nén ngữ cảnh `/compact`.

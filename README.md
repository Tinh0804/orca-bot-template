# 🚀 Hướng Dẫn Thiết Lập Antigravity (AGY) & Orca Platform

[![OS Support](https://img.shields.io/badge/OS-Ubuntu%20%7C%20macOS%20%7C%20Windows%20WSL2-blue)](README.md)
[![Agent](https://img.shields.io/badge/Agent-Antigravity%20(AGY)-purple)](docs/05-antigravity-deep-dive.md)
[![Bot](https://img.shields.io/badge/Orchestrator-Orca%20Bot%20(Zip)-green)](docs/06-orca-bot-deep-dive.md)
[![Skills](https://img.shields.io/badge/Skills-skills--antigravity-orange)](https://github.com/manhhuy140805/skills-antigravity)
[![License](https://img.shields.io/badge/License-MIT-brightgreen)](README.md)

Kho lưu trữ tài liệu kỹ thuật, bộ cấu hình mẫu chuẩn hóa và hướng dẫn triển khai tập trung **100% vào Antigravity (AGY)** và **Orca Platform (Orca Bot Zip)**, hỗ trợ đầy đủ trên 3 hệ điều hành: **Ubuntu / Linux**, **macOS**, và **Windows (WSL2)**.

---

## 💡 Hệ thống AGY & Orca Bot Có Thể Làm Được Gì? (Capabilities & Superpowers)

Sự kết hợp giữa **Orca Platform** (Nền tảng điều phối đa agent) và **Antigravity - AGY** (CLI Engine lập trình thực chiến) tạo ra một cỗ máy phát triển phần mềm tự động hóa gần như 100%:

### 1. 🤖 Điều phối Đa Agent Tự động (Autonomous Multi-Agent Orchestration)
- **Orca Bot (Zip)** đóng vai trò như một **Tech Lead / Engineering Manager**: tiếp nhận yêu cầu từ lập trình viên, đọc tài liệu spec, chia nhỏ nhiệm vụ và phân công vào từng terminal worker đang mở sẵn (`orca terminal send`).
- Điều phối song song nhiều terminal: một worker giải quyết backend, một worker làm frontend, một worker viết test mà không gây xung đột tài nguyên.

### 2. 💻 Lập trình Độc lập với Quy trình TDD Nghiêm ngặt
- **AGY CLI** chạy trực tiếp trong terminal với quyền hạn được kiểm soát (`permissions.allow`).
- Tự động tra cứu tài liệu mới nhất qua `ctx7` (Context7), định nghĩa DTOs/Interfaces, viết unit tests kiểm thử trước (Red phase), viết code xử lý (Green phase) và tự động chạy `typecheck`, `lint`, `test`, `build`.

### 3. 🔄 Khép kín Toàn bộ Vòng đời Pull Request (Self-Contained PR Lifecycle)
- Worker AGY tự tạo nhánh Git (`feat/...`), commit chuẩn **Conventional Commits** và mở Pull Request qua GitHub CLI (`gh pr create`).
- Khi PR mở, hệ thống kích hoạt **Auto-Reviewer Bot** (`github.pr_opened`) phân tích từng dòng diff và để lại nhận xét chuẩn kỹ thuật (`[LGTM]` hoặc `[CHANGES_REQUESTED]`).
- Worker tự đọc review feedback, tự sửa code, commit và push cập nhật. Vòng lặp phản biện/sửa lỗi diễn ra tự động cho đến khi đạt **100% sạch lỗi và 0 unresolved threads**.

### 4. ⚡ Tự động Squash-Merge An toàn Tuyệt đối
- Ngay khi thỏa mãn đồng thời 3 điều kiện:
  1. Bot Review chính thức kết luận `[LGTM]`.
  2. 0 unresolved review threads trên GitHub.
  3. 100% CI Checks xanh (`SUCCESS`).
- Hệ thống tự động thực thi **Squash-Merge vào `main`**, xóa nhánh làm việc, đóng task trong hệ thống quản lý và tự động giao tiếp task tiếp theo.

### 5. 💰 Tiết kiệm tới 80% Chi phí Quota AI Token
- Sử dụng cơ chế **Event-Driven Watcher** (`watch-pr`) thay vì chạy cron/timer polling lặp lại làm phình context.
- Giám sát trạng thái siêu nhẹ qua JSON (`gh pr view --json`) thay vì in toàn màn hình terminal (tiết kiệm hàng ngàn token mỗi lượt kiểm tra).
- Tích hợp thanh **Powerline Statusline** đo đạc % Context Window thời gian thực kèm cảnh báo nén ngữ cảnh (`/compact`) và reset phiên (`new-chat`).

---

## 🌟 Bộ Kỹ Năng Đề Xuất Cho AGY (Antigravity Skills Collection)

Để AGY phát huy tối đa khả năng lập trình an toàn và tuân thủ chuẩn mực dự án, hệ thống sử dụng kho kỹ năng mở rộng tại:  
👉 **Repository:** [manhhuy140805/skills-antigravity](https://github.com/manhhuy140805/skills-antigravity)

### Cài đặt nhanh toàn bộ Skill (1-Click Install):
```bash
# Clone toàn bộ bộ skill vào thư mục cấu hình toàn cục của AGY
git clone https://github.com/manhhuy140805/skills-antigravity.git ~/.gemini/config/skills
```

### Bảng Tổng hợp Kỹ năng Đang Sử Dụng:

| Kỹ Năng (Skill) | Liên kết GitHub | Vai trò & Ứng Dụng Thực Chiến |
| :--- | :--- | :--- |
| **`agent-workflow`** | [agent-workflow ↗](https://github.com/manhhuy140805/skills-antigravity/tree/main/agent-workflow) | **Quy trình làm việc chuẩn mực 7 giai đoạn:** Điều phối toàn diện từ tiếp nhận task, grilling yêu cầu, phân nhánh Git, TDD implementation, quality gate đến PR review loop. |
| **`frontend-backend-integration`** | [frontend-backend-integration ↗](https://github.com/manhhuy140805/skills-antigravity/tree/main/frontend-backend-integration) | **Tích hợp Frontend - Backend an toàn:** Tiêu thụ API contract chuẩn (Auth, Profiles, CRUD, Upload, Pagination), coi Backend là nguồn sự thật bất biến (Read-only). |
| **`git-convention`** | [git-convention ↗](https://github.com/manhhuy140805/skills-antigravity/tree/main/git-convention) | **Quy chuẩn Git chuyên nghiệp:** Chuẩn hóa Conventional Commits, quy tắc đặt tên branch, cấu trúc PR description và quy trình squash-merge an toàn. |
| **`project-task-rules`** | [project-task-rules ↗](https://github.com/manhhuy140805/skills-antigravity/tree/main/project-task-rules) | **Quy tắc can thiệp mã nguồn:** Giới hạn phạm vi thay đổi tối thiểu, kiểm thử trước/sau chỉnh sửa, chống sửa code lan man và xuất báo cáo hoàn tất chuẩn. |
| **`worktree-setup`** | [worktree-setup ↗](https://github.com/manhhuy140805/skills-antigravity/tree/main/worktree-setup) | **Quản lý Git Worktree cô lập:** Khởi tạo workspace độc lập tại `.worktrees/` để thực hiện nhiều task cùng lúc mà không làm gián đoạn nhánh hiện tại. |
| **`general-analysis-report`** | [general-analysis-report ↗](https://github.com/manhhuy140805/skills-antigravity/tree/main/general-analysis-report) | **Báo cáo kỹ thuật đa chiều:** Phân tích mã nguồn chuyên sâu, đánh giá rủi ro kiến trúc, tổng hợp đa góc nhìn với các mức độ kiểm chứng bằng chứng rõ ràng. |
| **`workspace-and-git-rules`** | [workspace-and-git-rules ↗](https://github.com/manhhuy140805/skills-antigravity/tree/main/workspace-and-git-rules) | **Bảo mật mã nguồn & Secrets:** Bảo vệ an toàn các tệp nhạy cảm (`.env`, private keys), thiết lập ranh giới thao tác an toàn khi chạy các lệnh shell. |
| **`pr-auto-orchestration`** | [Xem trong templates ↗](templates/orca/bot/skills/pr-auto-orchestration/SKILL.md) | **Điều phối PR Event-Driven (Orca Bot):** Kỹ năng cốt lõi của Bot Zip để gắn `watch-pr`, theo dõi CI failure và tự động squash-merge khi đủ điều kiện. |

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

## ⚡ Cài đặt Nhanh Cấu hình AGY & Orca (Dưới 3 Phút)

### 1. Trên Ubuntu / Linux / WSL2:
```bash
# Clone repository về máy
git clone https://github.com/manhhuy140805/setup-agy-and-bot-orca.git
cd setup-agy-and-bot-orca

# Chạy script cấu hình tự động (tự nhận diện $HOME và $USER)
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
        Skills["Skills: agent-workflow, git-convention..."]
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

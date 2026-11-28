# Kiến trúc Tổng thể Hệ thống AGY & Orca Bot

Tài liệu này mô tả chi tiết kiến trúc kết hợp giữa **Antigravity (AGY)** và **Orca Bot (Zip)**, tạo nên một hệ sinh thái phát triển phần mềm tự động hóa cao cấp, hiệu quả và tối ưu hóa chi phí (Quota AI).

---

## 1. Sơ đồ Kiến trúc Tổng thể (System Architecture)

```mermaid
flowchart TD
    subgraph Host["Host Operating System (Ubuntu / macOS / Windows WSL2)"]
        subgraph DevEnv["Development Environment & Tooling"]
            Node["Node.js (v24 LTS via nvm)"]
            Bun["Bun Runtime (v1.2+)"]
            GitGH["Git & GitHub CLI (gh v2.60+)"]
            BacklogCLI["Backlog CLI (v1.57.4)"]
            Ctx7CLI["Context7 CLI (ctx7)"]
            SQLite["SQLite3 (WAL Mode)"]
        end

        subgraph AGY["Antigravity Ecosystem (AGY)"]
            AGYBin["AGY CLI Binary (~/.local/bin/agy)"]
            AGYConf["Config & Settings (~/.gemini/antigravity-cli/settings.json)"]
            Statusline["Statusline Script (statusline.sh)"]
            Rules["Global Rules (GEMINI.md)"]
            Hooks["Lifecycle Hooks (hooks.json)"]
            MCP["MCP Config (mcp_config.json: Claude-Mem)"]
        end

        subgraph OrcaApp["Orca Workspace & Bot Platform"]
            OrcaBin["Orca IDE & CLI Engine"]
            OrcaShim["Orca CLI Shim (PATH: orca)"]
            ZipBot["Orca Bot: Zip (Agent: Antigravity)"]
            BotSOUL["Bot Identity (SOUL.md)"]
            BotMem["Long-term Memory (MEMORY.md + journal/)"]
            BotSOP["Orchestration SOP (orchestration-automation.md)"]
            PRSkill["PR Auto-Orchestration Skill"]
        end

        subgraph Terminals["Managed Terminals / Worktrees"]
            Term1["Worker Terminal 1 (Feature Task)"]
            Term2["Worker Terminal 2 (Refactor/Bugfix)"]
        end
    end

    subgraph CloudServices["External Cloud & Collaboration Services"]
        GitHub["GitHub (Repo, Actions CI, PRs, Reviews)"]
        Linear["Linear (Issue Tracking)"]
        Slack["Slack (Team Communication)"]
        GeminiAPI["Google Gemini AI API (3.8 Flash / Pro)"]
    end

    %% Interactions
    OrcaBin --> OrcaShim
    ZipBot --> BotSOUL
    ZipBot --> BotMem
    ZipBot --> BotSOP
    ZipBot --> PRSkill
    ZipBot -- "Orchestration & Dispatch" --> Term1
    ZipBot -- "Orchestration & Dispatch" --> Term2
    
    Term1 --> AGYBin
    Term2 --> AGYBin
    AGYBin --> AGYConf
    AGYBin --> Rules
    AGYBin --> Hooks
    AGYBin --> MCP
    AGYBin --> Statusline
    AGYBin --> DevEnv

    OrcaApp <--> GitHub
    OrcaApp <--> Linear
    OrcaApp <--> Slack
    AGYBin <--> GeminiAPI
    ZipBot <--> GeminiAPI
```

---

## 2. Các Thành phần Cốt lõi & Vai trò

### 2.1. Antigravity (AGY CLI & Engine)
- **Đường dẫn cài đặt:** `~/.local/bin/agy` (ELF trên Linux, Mach-O trên macOS, hoặc PE/WSL trên Windows).
- **Cấu hình trung tâm:** Thư mục `~/.gemini/`
  - `antigravity-cli/settings.json`: Thiết lập model mặc định (`Gemini 3.8 Flash`), agent mode (`accept-edits`), quyền auto-allow cho các lệnh phổ biến (git, npm, docker).
  - `antigravity-cli/statusline.sh`: Script hiển thị trạng thái động tại chân màn hình terminal: Thư mục hiện tại (Workspace), Git Branch, thống kê thay đổi file `+A ~M -D`, và phần trăm sử dụng Context Window (`ctx XX%`).
  - `GEMINI.md`: Bộ quy tắc vàng (User Global Rules) định hướng AI:
    - Tra cứu tài liệu thư viện mới nhất qua `ctx7`.
    - Chuẩn thiết kế API Endpoint RESTful thống nhất.
    - Quy ước Git Commit (Conventional Commits) và quản lý worktree.
  - `config/hooks.json`: Tự động hook vào các sự kiện `PreInvocation`, `PostInvocation`, `PreToolUse`, `PostToolUse`, `Stop` để đồng bộ ngữ cảnh bộ nhớ (`memory-guard.js`) và Orca status.
  - `config/mcp_config.json`: Cấu hình máy chủ Model Context Protocol (MCP) như `claude-mem` cho persistent memory dài hạn.

### 2.2. Orca Platform & Orca Bot (Zip)
- **Orca IDE & CLI:** Nền tảng điều phối đa agent hàng đầu, quản lý workspaces, terminals, background automations và connectors (GitHub App, Linear, Slack).
- **Orca CLI Shim:** Script đại diện tại `~/.local/bin/orca` (hoặc `/usr/local/bin/orca`) chuyển tiếp mọi lệnh tới lõi AppImage hoặc bundle của Orca.
- **Bot Zip (`~/.orca/bots/zip-2/`):**
  - Trợ lý điều phối cấp cao chạy trên engine `antigravity`.
  - **`bot.json`:** Định danh bot, model, avatar.
  - **`SOUL.md`:** Tính cách, nguyên tắc phản hồi súc tích, trung thực, định dạng markdown chuẩn.
  - **`MEMORY.md`:** Bộ nhớ lưu trữ vĩnh viễn các quyết định kiến trúc, quy tắc phân bổ tài nguyên và chính sách merge code.
  - **`memory/journal/`:** Nhật ký công việc theo tháng (`YYYY-MM.md`) ghi nhận các PR đã merge, các mốc milestone hoàn thành.
  - **`memory/orchestration-automation.md`:** Quy trình thao tác chuẩn (SOP) điều phối worker, bắt buộc dùng event-driven thay polling, thực thi kiểm tra review nghiêm ngặt (`Strict Review Loop`).
  - **`skills/pr-auto-orchestration/SKILL.md`:** Kỹ năng xử lý toàn bộ vòng đời Pull Request, tự động tương tác với CI, thu thập bot review, và thực hiện auto squash-merge khi đủ điều kiện.

### 2.3. Hệ thống Tooling Đi Kèm
- **`ctx7` (Context7 CLI):** Công cụ tra cứu tài liệu mới nhất trực tiếp từ kho lưu trữ thư viện chính thống, ngăn chặn hallucination từ training data cũ.
- **`backlog` (Backlog.md v1.57.4):** CLI quản lý task board phân tán trực tiếp trong mã nguồn Git (`Backlog.md`), thay thế các file task doc cồng kềnh, phân chia task theo format chuẩn `TASK-XXX`.
- **`Supermemory` & `Claude-Mem`:** Lưu trữ ngữ cảnh qua các phiên làm việc, tự động gợi ý bài học và kinh nghiệm từ các dự án trước.
- **`gh` (GitHub CLI):** Tương tác với GitHub API, kiểm tra checks CI, quản lý Pull Requests, đọc logs CI lỗi mà không cần rời terminal.

---

## 3. Luồng Hoạt động Chuẩn (Workflow Lifecycle)

```mermaid
sequenceDiagram
    autonumber
    actor Dev as Lập trình viên (Chủ sở hữu)
    participant Zip as Orca Bot (Zip / Coordinator)
    participant Term as Worker Terminal (AGY)
    participant GH as GitHub (Repo & Actions)
    participant Reviewer as Auto-Reviewer Bot

    Dev->>Zip: Giao task: "Triển khai M10-T04 (Backlog TASK-2)"
    Zip->>Zip: Tạo Item theo dõi (orca bot item add)
    Zip->>Term: Giao spec cho terminal đang mở sẵn (orca terminal send)
    
    activate Term
    Note over Term: Worker AGY đọc Backlog.md,<br/>lập trình TDD, chạy unit test,<br/>kiểm tra lint & typecheck.
    Term->>GH: Commit & Tạo Pull Request (gh pr create)
    Term-->>Zip: Thông báo PR đã mở (PR #72)
    deactivate Term

    Zip->>GH: Gắn event watcher (orca automations watch-pr #72)
    Zip->>Zip: Đặt Item sang trạng thái Waiting (orca bot item set --status waiting)

    par CI Run & Auto Review
        GH->>GH: Kích hoạt GitHub Actions CI (Lint, Test, Build)
        GH->>Reviewer: Event github.pr_opened kích hoạt Reviewer
        activate Reviewer
        Reviewer->>GH: Đọc diff, kiểm tra quy chuẩn kiến trúc
        Reviewer->>GH: Gửi review chính thức: [LGTM] hoặc [CHANGES_REQUESTED]
        deactivate Reviewer
    end

    GH-->>Zip: Event watch-pr đánh thức Zip khi CI và Review hoàn tất
    Zip->>GH: Kiểm tra điều kiện: CI 3/3 SUCCESS + [LGTM] + 0 unresolved threads
    
    alt Có lỗi hoặc Changes Requested
        Zip->>Term: Đẩy lỗi/feedback vào terminal để worker sửa
        Term->>GH: Push commit sửa đổi
        Note over Zip,GH: Vòng lặp review lặp lại đến khi [LGTM]
    else Đạt 100% điều kiện an toàn
        Zip->>GH: Tự động Squash-Merge PR vào main (gh pr merge --squash)
        Zip->>Zip: Đóng Item (orca bot item done), ghi journal
        Zip-->>Dev: Báo cáo kết quả hoàn thành với link PR
    end
```

---

## 4. Nguyên tắc Vàng trong Quản lý Tài nguyên & Quota

1. **Tái sử dụng Terminal:** Tuyệt đối không sinh thêm worktree hoặc cửa sổ terminal thừa thãi. Tối đa 1-2 terminal làm việc luân phiên trên mỗi repository.
2. **Event-Driven thay cho Polling:** Cấm hoàn toàn cron `* * * * *` hoặc timer lặp để đọc PR/terminal. Mọi hành động đều thức dậy dựa trên Webhook/Event (`github.pr_opened`, `github.ci_failed`, `watch-pr`).
3. **Giám sát siêu nhẹ (Zero-Overhead Inspection):** Không bao giờ dùng `orca terminal read --screen` (ngốn 3.000–5.000 tokens). Dùng `gh pr view --json` hoặc `orca terminal read --limit 5` (~50 tokens).
4. **Vòng đời Phiên Chat Ngắn Gọn:** Định kỳ chạy `/compact` hoặc khởi động phiên mới bằng `orca bot new-chat` sau mỗi milestone để giữ token cache luôn sạch sẽ và tiết kiệm tới 80% chi phí Quota.

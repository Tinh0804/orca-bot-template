# Kiến trúc Tổng thể Hệ thống AGY & Orca Bot

Tài liệu này tập trung mô tả chi tiết kiến trúc và luồng tích hợp giữa **Antigravity (AGY)** và **Orca (Orca Bot Zip)**.

---

## 1. Sơ đồ Kiến trúc Cốt lõi (Core Architecture)

```mermaid
flowchart TD
    subgraph Host["Host Machine (Linux / macOS / Windows WSL2)"]
        subgraph AGYLayer["1. Antigravity Ecosystem (AGY Engine)"]
            AGYBin["AGY CLI Binary (~/.local/bin/agy)"]
            AGYSettings["Settings (~/.gemini/antigravity-cli/settings.json)"]
            AGYStatusline["Powerline Statusline (statusline.sh)"]
            AGYRules["Global Rules (~/.gemini/GEMINI.md)"]
            AGYHooks["Lifecycle Hooks (~/.gemini/config/hooks.json)"]
            AGYMCP["MCP Config (~/.gemini/config/mcp_config.json)"]
            
            AGYBin --> AGYSettings
            AGYBin --> AGYStatusline
            AGYBin --> AGYRules
            AGYBin --> AGYHooks
            AGYBin --> AGYMCP
        end

        subgraph OrcaLayer["2. Orca Platform & Bot Architecture"]
            OrcaApp["Orca IDE & Engine"]
            OrcaShim["Orca CLI Shim (~/.local/bin/orca)"]
            
            subgraph BotZip["Orca Bot: Zip (~/.orca/bots/zip-2/)"]
                BotJSON["Identity (bot.json: agent=antigravity)"]
                BotSOUL["Persona & Mission (SOUL.md)"]
                BotMEM["Long-term Memory (MEMORY.md + journal/)"]
                BotSOP["Orchestration SOP (orchestration-automation.md)"]
                BotSkill["PR Auto-Orchestration (skills/pr-auto-orchestration/)"]
            end
            
            OrcaApp --> OrcaShim
            OrcaApp --> BotZip
        end

        subgraph Terminals["3. Managed Worker Terminals (AGY Instances)"]
            Term1["Worker Terminal 1 (AGY Session)"]
            Term2["Worker Terminal 2 (AGY Session)"]
        end
    end

    %% Interactions
    OrcaShim <--> OrcaApp
    BotZip -- "Dispatch task qua orca terminal send" --> Term1
    BotZip -- "Dispatch task qua orca terminal send" --> Term2
    Term1 --> AGYBin
    Term2 --> AGYBin
    BotZip -- "Giám sát event qua orca automations watch-pr" --> OrcaApp
```

---

## 2. Hai Trụ Cột Chính của Hệ thống

### 2.1. Antigravity (AGY) - Engine Thực thi Lập trình
AGY là CLI và Agentic AI engine chạy trực tiếp trên các terminal worker:
- **`agy` Binary:** Khởi chạy phiên lập trình AI có khả năng đọc/ghi file, thực thi lệnh shell trong môi trường kiểm soát.
- **`settings.json`:** Cấu hình model (`Gemini 3.8 Flash`), chế độ `accept-edits` (tự động nhận diện thay đổi), danh sách lệnh shell được phép chạy tự động (`permissions.allow`).
- **`statusline.sh`:** Script hiển thị thanh trạng thái thời gian thực: Thư mục làm việc, Git branch, số file thay đổi (`+A ~M -D`), và phần trăm sử dụng Context Window.
- **`GEMINI.md`:** Quy chuẩn lập trình toàn cục được nạp vào mọi phiên làm việc của AGY.
- **`hooks.json` & `mcp_config.json`:** Can thiệp vào vòng đời Agent (`PreInvocation`, `Stop`, `PreToolUse`) và tích hợp MCP server.

### 2.2. Orca Platform & Orca Bot (Zip) - Nền tảng Điều phối & Tự động hóa
Orca đóng vai trò là hệ điều hành đa agent, quản lý phiên làm việc và kết nối các dịch vụ:
- **`orca` CLI Shim:** Cầu nối dòng lệnh để quản lý worktrees, terminals, automations và bot items.
- **Bot Zip (`~/.orca/bots/zip-2/`):** Bot điều phối cấp cao chạy trên agent `antigravity`:
  - `bot.json`: Khai báo bot và trỏ agent engine về `antigravity`.
  - `SOUL.md`: Quy định phong cách làm việc ngắn gọn, chuẩn xác, tập trung vào kết quả.
  - `MEMORY.md`: Ghi nhớ các quyết định kiến trúc, quy tắc tái sử dụng terminal, chính sách merge.
  - `memory/orchestration-automation.md`: SOP chuẩn về điều phối, bắt buộc dùng event-driven watcher (`watch-pr`) thay vì polling lặp lại.
  - `skills/pr-auto-orchestration/SKILL.md`: Kỹ năng kiểm tra chất lượng tự động (CI 100% green + Bot Review `[LGTM]` + 0 unresolved threads) và tự động squash-merge.

---

## 3. Luồng Phối hợp Giữa Orca và AGY (Chuẩn Matt Pocock)

Quy trình điều phối thực hiện qua 6 giai đoạn tiêu chuẩn kỹ nghệ:

1. **Thẩm vấn Kỹ thuật (Grilling - `/grill-me`):** Orca Coordinator (Zip) phỏng vấn lập trình viên để làm rõ yêu cầu, rà soát edge cases và chốt thiết kế trước khi code.
2. **Lập Spec & Chia Tickets (`/to-spec` $\rightarrow$ `/to-tickets`):** Chuyển kết quả thẩm vấn thành bản đặc tả kỹ thuật và chia nhỏ thành các tracer-bullet tickets độc lập kèm khai báo blocking edges.
3. **Dispatch & Lập trình TDD (`/tdd`):** Giao ticket vào terminal worker với cửa sổ ngữ cảnh mới tinh tươm (Fresh Context Window). Worker AGY lập trình theo chu trình Red $\rightarrow$ Green $\rightarrow$ Refactor.
4. **Đánh giá Hai Trục (`/code-review`):** Worker tự đối chiếu mã nguồn trên 2 trục: Trục Tiêu chuẩn (Standards) và Trục Nghiệm thu (Spec Acceptance), đảm bảo 100% checks xanh.
5. **Mở PR Chuẩn (`/pr`) & Theo dõi Event (`watch-pr`):** Mở PR với bằng chứng Before/After và nhận định Two-way door. Zip gắn watcher sự kiện và tiến hành vòng lặp phản biện/sửa lỗi cho đến khi Bot Review đạt `[LGTM]`.
6. **Auto Squash-Merge & Retrospective (`/retro`):** Tự động squash-merge vào nhánh chính và lưu đúc rút kinh nghiệm vào `MEMORY.md`.

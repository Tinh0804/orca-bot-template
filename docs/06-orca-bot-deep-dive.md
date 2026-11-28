# Phân tích Chuyên sâu Orca Bot (Zip - Điều phối viên Tự động)

Tài liệu này giải thích chi tiết cấu trúc, cơ chế hoạt động và quy trình điều phối cao cấp của **Zip** - Orca Bot quản trị và tự động hóa trong hệ thống.

---

## 1. Cấu trúc Thư mục Bot Zip (`~/.orca/bots/zip-2/`)

```
~/.orca/bots/zip-2/
├── bot.json                           # Định danh bot trong Orca Engine
├── SOUL.md                            # Bản sắc, cá tính và phong cách làm việc
├── MEMORY.md                          # Bộ nhớ ngắn-dài hạn tổng hợp (One-liner facts)
├── memory/
│   ├── journal/                       # Nhật ký hoàn thành công việc theo tháng
│   │   ├── 2026-11.md                 # Log chi tiết các PR đã merge, mốc milestone
│   │   └── ...
│   └── orchestration-automation.md    # SOP điều phối chi tiết và quy chuẩn review
└── skills/
    └── pr-auto-orchestration/
        └── SKILL.md                   # Kỹ năng xử lý PR và auto squash-merge
```

---

## 2. Các Thành phần Định nghĩa Bot

### 2.1. `bot.json` (Identity)
```json
{
  "id": "d9fc96d3-b0b6-4c81-a247-0f58d3044f96",
  "name": "Zip",
  "agent": "antigravity",
  "avatar": "mascot:T1",
  "members": []
}
```
Bot được cấu hình chạy trên lõi `antigravity`, cho phép tận dụng trọn vẹn sức mạnh của Gemini 3.8 và khả năng can thiệp hệ thống sâu.

### 2.2. `SOUL.md` (Triết lý Hoạt động)
- **Tập trung vào hành động:** Tìm kiếm, đọc và thực hiện tác vụ trực tiếp trên các workspace, repo hoặc công cụ được chỉ định.
- **Báo cáo chuẩn mực:** Kết quả báo cáo luôn ngắn gọn, rõ ràng, mang tính kỹ thuật cao (high-signal), không viết lời chào hỏi rườm rà.

### 2.3. `MEMORY.md` (Bộ nhớ Bất biến)
Quy tắc quản lý bộ nhớ:
- Mỗi dòng là một sự kiện/quy tắc cụ thể, có đánh dấu ngày tháng (`YYYY-MM-DD`).
- **Không bao giờ lưu secrets hay API keys.**
- Quản lý quy chuẩn dự án:
  - *Nguyên tắc tái sử dụng tài nguyên:* Không tự ý tạo thêm worktree hay mở cửa sổ thừa thãi.
  - *Nguyên tắc tắt tiến trình:* Tắt các server FE/BE không cần thiết trong quá trình code để giải phóng RAM cho hệ thống.
  - *Quyền hạn Merge:* Với `vidzflow`, Zip được toàn quyền auto squash-merge khi 100% checks xanh và có Bot Review `[LGTM]`.

---

## 3. Quy trình Điều phối Tiêu chuẩn (SOP: `orchestration-automation.md`)

### 3.1. Phân chia vai trò rõ ràng:
- **Coordinator (Zip):**
  - Tiếp nhận yêu cầu từ chủ sở hữu.
  - Phân tích spec và chia nhỏ thành các task cụ thể.
  - Tạo Item theo dõi (`orca bot item add`).
  - Giao việc cho Terminal Worker đang mở sẵn (`orca terminal send`).
  - Gắn event watcher (`orca automations watch-pr`).
  - Thực hiện merge code khi hoàn tất.
- **Worker (Terminal Agent):**
  - Tiếp nhận spec và trực tiếp code trong repository.
  - Viết tests, chạy kiểm tra và tự fix lỗi trong môi trường local.
  - Commit, push và mở PR qua `gh pr create`.
  - Làm chủ toàn bộ vòng đời PR cho tới khi đạt trạng thái mergeable.

### 3.2. Quy tắc Vòng lặp Review Nghiêm ngặt (Strict Review Loop)
Zip áp dụng cơ chế kiểm soát chất lượng nhiều lớp trước khi bất kỳ dòng code nào được hợp nhất vào nhánh `main`:

```mermaid
flowchart TD
    Start["Worker Mở PR"] --> CheckReviews{"Có Bot Review chưa?"}
    CheckReviews -- Chưa --> WaitReview["Chờ Bot Review nộp báo cáo"]
    WaitReview --> CheckReviews
    
    CheckReviews -- Đã có --> EvaluateReview{"Kết luận Bot Review?"}
    EvaluateReview -- "[CHANGES_REQUESTED] hoặc [BLOCKING]" --> SendFix["Gửi Feedback sang Worker sửa"]
    SendFix --> WorkerFix["Worker sửa code & push commit mới"]
    WorkerFix --> WaitReview
    
    EvaluateReview -- "[LGTM]" --> CheckThreads{"Còn Unresolved Threads?"}
    CheckThreads -- Còn --> ResolveThreads["Yêu cầu giải quyết toàn bộ threads"]
    ResolveThreads --> WaitReview
    
    CheckThreads -- "0 Threads" --> CheckCI{"CI 100% Green (3/3 SUCCESS)?"}
    CheckCI -- Failed --> FixCI["Gửi log CI lỗi sang Worker fix"]
    FixCI --> WorkerFix
    
    CheckCI -- "Tất cả Xanh" --> MergeGate{"Có quyền Auto-Merge?"}
    MergeGate -- "VidzFlow (Được cấp quyền)" --> SquashMerge["Auto Squash-Merge vào Main"]
    MergeGate -- "Dự án khác" --> ReportReady["Báo cáo Ready-to-Merge cho Chủ sở hữu"]
    
    SquashMerge --> CloseItem["Đóng Item & Ghi Journal"]
    CloseItem --> Finish["Hoàn tất Milestone"]
```

---

## 4. Định dạng Báo cáo Bot Review Chuẩn

Để tránh lãng phí token và giúp Worker Agent nắm bắt lỗi tức thì, format báo cáo review bắt buộc tuân theo 5 mục:
1. **Verdict:** `[LGTM]` hoặc `[CHANGES_REQUESTED]`
2. **What changed:** Tóm tắt ngắn gọn các file thay đổi (bullet points kèm đường dẫn).
3. **Verification:** Báo cáo kiểm thử (`tests pass, lint pass, build ok`).
4. **Action items:** Nếu có lỗi, chỉ rõ chính xác `file:line`, nguyên nhân và giải pháp sửa chữa.
5. **Merge danger:** Đánh giá rủi ro (Two-way door, blast radius).

---

## 5. Mẫu Spec Ticket Điều Phối Chuẩn (Task Spec Template)

Khi Coordinator giao việc cho Worker Terminal qua `orca terminal send` hoặc ghi nhận trong backlog:
- **Template Spec Ticket chuẩn:** [task-spec-template.md](../templates/spec-ticket/task-spec-template.md)
  - Bao quát 8 phần cốt lõi: Metadata, Context & Mục tiêu, Ràng buộc kiến trúc, Scope file (tạo mới/sửa/cấm sửa), Quy trình triển khai TDD, Lệnh kiểm thử nghiệm thu (DoD), Quy tắc vòng đời PR tự quản và Đánh giá rủi ro.
- **Ví dụ mẫu thực tế:** [sample-task-spec.md](../templates/spec-ticket/sample-task-spec.md)
  - Tác vụ thực tế `M10-T04: Zero-Cost TTS Strategy Router & Audio Upload`.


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

## 3. Quy trình Điều phối Chuẩn Matt Pocock (Engineering Main Flow)

Hệ thống áp dụng chuẩn mực kỹ nghệ **Matt Pocock (`mattpocock/skills`)** ("Plug-and-play, not vibe coding"), chia thành 6 giai đoạn rõ ràng:

### 3.1. Sơ đồ Luồng Kỹ nghệ (Idea → Ship):
```mermaid
flowchart TD
    Idea["1. Tiếp nhận Ý tưởng"] --> Grill["2. Thẩm vấn Kỹ thuật<br/>(/grill-me / grill-with-docs)"]
    Grill --> Spec["3. Lập Bản Đặc tả Kỹ thuật<br/>(/to-spec)"]
    Spec --> Tickets["4. Chia Tracer-Bullet Tickets<br/>(/to-tickets + Khai báo Blocking Edges)"]
    
    subgraph Execution["Vòng Lặp Thực Thi Độc Lập (Fresh Context)"]
        Tickets --> Dispatch["Giao việc sang Worker Terminal<br/>(orca terminal send)"]
        Dispatch --> TDD["Lập trình TDD (/tdd)<br/>Red ➔ Green ➔ Refactor"]
        TDD --> Review["Kiểm thử Hai Trục (/code-review)<br/>Standards + Spec Acceptance"]
        Review --> PR["Mở PR Chuẩn (/pr)<br/>Evidence + Two-Way Door Call"]
    end

    PR --> Watcher["5. Event-Driven Watcher (watch-pr)<br/>Bot Review Loop ([LGTM] + 0 Threads)"]
    Watcher --> Gate{"Đạt 100% Điều Kiện?"}
    Gate -- Chưa --> Fix["Đẩy feedback cho Worker sửa"]
    Fix --> Watcher
    Gate -- Thỏa mãn --> Merge["6. Auto Squash-Merge vào Main"]
    Merge --> Retro["7. Đúc Rút Bài Học (/retro)<br/>Cập nhật MEMORY.md & Journal"]
```

### 3.2. Chi tiết 6 Giai đoạn Vận hành:
1. **Giai đoạn 1: Thẩm vấn Kỹ thuật (Grilling - `/grill-me` / `/grill-with-docs`):**
   - Coordinator phỏng vấn Socratic để làm rõ edge cases, dữ liệu trạng thái, rủi ro trước khi viết code.
   - Ghi nhận thuật ngữ vào `GLOSSARY.md` và các quyết định vào ADRs.
2. **Giai đoạn 2: Lập Spec & Phân rã Tickets (`/to-spec` $\rightarrow$ `/to-tickets`):**
   - Chuyển ý tưởng thành bản đặc tả kỹ thuật (`spec.md`).
   - Chia nhỏ thành các **tracer-bullet tickets** độc lập, khai báo rõ ràng các **blocking edges** (mối liên hệ phụ thuộc giữa các ticket).
3. **Giai đoạn 3: Thực thi TDD Độc lập (`/implement` & `/tdd`):**
   - Áp dụng **Context Hygiene**: Mỗi ticket được xử lý trong một cửa sổ ngữ cảnh mới tinh tươm (Fresh Context Window) để giữ mô hình trong "Smart Zone" (~150k tokens).
   - Chu trình TDD 3 pha: **Red** (test fail) $\rightarrow$ **Green** (code tối thiểu để pass) $\rightarrow$ **Refactor** (tối ưu hóa code).
4. **Giai đoạn 4: Đánh giá Hai Trục (`/code-review`):**
   - Trục Tiêu chuẩn (Standards): Lint, format, kiến trúc, kiểu dữ liệu.
   - Trục Đặc tả (Spec): Đối chiếu 100% Acceptance Criteria của ticket.
5. **Giai đoạn 5: Định dạng PR & Vòng lặp Review (`/pr` & `watch-pr`):**
   - Định dạng PR chuẩn: bằng chứng trước/sau (before/after), nhận định rủi ro (Two-way door vs One-way door).
   - Gắn `watch-pr` tự động; vòng lặp review và phản biện tiếp diễn cho đến khi Bot Review nộp `[LGTM]` và không còn unresolved thread nào.
6. **Giai đoạn 6: Auto Squash-Merge & Retrospective (`/retro`):**
   - Tự động squash-merge vào nhánh chính và đóng ticket.
   - Chạy `/retro` để đúc rút bài học, chuyển hóa lỗi cơ học thành automated checks và lưu bài học vào `MEMORY.md`.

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


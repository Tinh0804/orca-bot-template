# Orchestration & Engineering Automation SOP (Matt Pocock Standard)

Quy trình thao tác chuẩn (SOP) áp dụng cho Orca Coordinator (Zip) và Worker Terminal (AGY), chuẩn hóa theo **Quy trình Kỹ nghệ Phần mềm của Matt Pocock (`mattpocock/skills`)**:

---

## 1. Sơ Đồ Tổng Quan Luồng Kỹ Nghệ (The Main Flow: Idea → Ship)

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

---

## 2. Chi Tiết 7 Giai Đoạn Kỹ Nghệ Chuẩn Matt Pocock

### Giai đoạn 1: Thẩm Vấn Kỹ Thuật (Grilling Phase - `/grill-me` / `/grill-with-docs`)
- **Mục tiêu:** Khử sạch mọi giả định sai lầm (assumptions) và lỗ hổng logic trước khi viết bất kỳ dòng code nào.
- **Hành động của Coordinator:**
  - Áp dụng phương pháp Socratic interview: đặt câu hỏi về edge cases, trạng thái dữ liệu (state), luồng ngoại lệ và trải nghiệm người dùng.
  - Ghi nhận các thuật ngữ vào `GLOSSARY.md` và các quyết định kiến trúc then chốt vào ADRs.
  - Nếu có câu hỏi cần trả lời bằng code chạy thử (UI layout, state phức tạp): rẽ nhánh sang **`/prototype`** qua **`/handoff`** để thử nghiệm trong thư mục cô lập rồi handoff kết luận quay lại.

### Giai đoạn 2: Lập Spec & Phân Rã Ticket Đồ Thị (`/to-spec` $\rightarrow$ `/to-tickets`)
- **`/to-spec`:** Chuyển đổi toàn bộ kết quả thẩm vấn thành bản đặc tả kỹ thuật toàn diện, bao gồm kiến trúc, API contracts và acceptance criteria.
- **`/to-tickets`:** Bẻ nhỏ spec thành các **tracer-bullet tickets** độc lập:
  - Mỗi ticket là một lát cắt hoàn chỉnh (end-to-end slice).
  - Khai báo rõ ràng **Blocking Edges** (ticket nào phụ thuộc vào ticket nào).
  - Quản lý phân tán qua `Backlog.md` (`TASK-XXX`) hoặc thư mục tickets.

### Giai đoạn 3: Triển Khai TDD Độc Lập (`/implement` & `/tdd`)
- **Nguyên tắc Vệ sinh Ngữ cảnh (Context Hygiene):**
  - Giữ giai đoạn Grilling $\rightarrow$ Spec $\rightarrow$ Tickets trong cùng một phiên chat.
  - Sau đó, mỗi ticket được thực thi trong một **Fresh Context Window** (`/clear` hoặc phiên terminal mới) để đảm bảo mô hình AI luôn nằm trong "Smart Zone" (~150k tokens, lý luận sắc bén nhất).
- **Quy trình TDD (`/tdd`):**
  1. **Red Phase:** Viết unit test mô tả hành vi kỳ vọng (test fail).
  2. **Green Phase:** Viết lượng mã nguồn tối thiểu để test pass.
  3. **Refactor Phase:** Tối ưu hóa code, chuẩn hóa đặt tên mà vẫn giữ 100% test xanh.

### Giai đoạn 4: Đánh Giá Chất Lượng Hai Trục (`/code-review`)
Worker tự kiểm tra diff trên 2 trục độc lập:
1. **Trục Tiêu Chuẩn (Standards Axis):** Tuân thủ `git-convention`, `project-task-rules`, RESTful API naming, không vi phạm bảo mật.
2. **Trục Đặc Tả (Spec Axis):** Đối chiếu từng tiêu chí nghiệm thu (Acceptance Criteria) trong ticket gốc.
- **Verification Gate:** 100% lệnh kiểm tra phải pass trước khi mở PR:
  ```bash
  npm run typecheck && npm run lint && npm run test && npm run build
  ```

### Giai đoạn 5: Định Dạng PR & Vòng Lặp Review (`/pr` & `watch-pr`)
- **Định dạng Body PR chuẩn Matt Pocock (`/pr`):**
  - Bằng chứng trực quan nhỏ nhất chứng minh thay đổi hoạt động (log test, ảnh chụp UI).
  - Bằng chứng Trước / Sau (Before / After).
  - Nhận định rủi ro: **Two-Way Door** (dễ revert) hay **One-Way Door** (cần migration database).
- **Vòng lặp Review Nghiêm ngặt (Strict Review Loop):**
  1. Coordinator gắn watcher sự kiện:
     ```bash
     orca automations watch-pr <owner/repo#n> --bot Zip --prompt "..."
     ```
  2. Báo cáo Bot Review bắt buộc có format 5 mục:
     - **Verdict:** `[LGTM]` hoặc `[CHANGES_REQUESTED]`
     - **What changed:** 2-4 bullet points kèm path file.
     - **Verification:** Tóm tắt tests/lint/build.
     - **Action items:** Chỉ rõ `file:line` và cách fix (nếu có lỗi).
     - **Merge danger:** Đánh giá rủi ro và blast radius.
  3. Nếu có phản biện, Worker sửa lỗi, commit và push lại. Vòng lặp tiếp diễn đến khi **Bot Review kết luận `[LGTM]` và 0 unresolved threads**.

### Giai đoạn 6: Auto Squash-Merge & Retrospective (`/retro`)
- Khi đủ 3 điều kiện: CI xanh 100% + Bot Review `[LGTM]` + 0 unresolved threads:
  - Thực hiện auto squash-merge: `gh pr merge <n> --squash --delete-branch`.
  - Đóng Item (`orca bot item done <n>`).
- **`/retro` - Tiến hóa Môi trường:**
  - Nhìn lại toàn bộ phiên làm việc, rút ra bài học kinh nghiệm.
  - Các lỗi cơ học $\rightarrow$ Chuyển hóa thành deterministic automated checks trong CI/linter.
  - Các phán đoán nghiệp vụ $\rightarrow$ Lưu vào `MEMORY.md` và `memory/journal/YYYY-MM.md` để các phiên sau không lặp lại.

---

## 3. Tối Ưu Quota AI Theo Chuẩn Kỹ Nghệ

1. **Self-Contained Worker:** Worker tự chịu trách nhiệm toàn bộ vòng đời ticket từ TDD đến khi PR mergeable.
2. **Ephemeral Runs (`--chat new`):** Cô lập các watcher vào phiên độc lập để không làm phình chat chính.
3. **Zero-Overhead Inspection:** Cấm `orca terminal read --screen`; 100% dùng `gh pr view --json` (~50 tokens) hoặc `orca terminal read --limit 5`.
4. **Context Hygiene:** Chạy `/compact` khi Context Gauge vượt 70%; chạy `new-chat` sau mỗi milestone lớn để reset chi phí turn từ 200k tokens về 3k tokens.

# Spec-to-Backlog & Supervised Worker Orchestration

Đọc file này khi cần điều phối từ spec (đặc biệt là **NotebookLM** qua `gemini-notebook-mcp`) sang **`Backlog.md`** và chia việc cho các worker qua `orca orchestration`.

---

## 1. Lấy Spec Theo Domain (NotebookLM → Codebase)
1. Nếu người dùng chỉ định NotebookLM (tên notebook, ID, hoặc domain):
   - Dùng `notebook_list` để xác định đúng notebook, sau đó dùng `notebook_query` (hoặc `source_describe` / `source_get_content`) để rút yêu cầu, ràng buộc, edge cases của đúng domain đó.
2. Đối chiếu nhanh hiện trạng codebase tại workspace đích (`AGENTS.md`, `.agent/`, cấu trúc module liên quan) để tránh tạo task trùng hoặc lệch kiến trúc.
3. Kiểm tra xem repo đã có `backlog/` chưa (`backlog task list --plain`); nếu chưa và được yêu cầu dùng `Backlog.md`, chạy `backlog init "<Project Name>" --defaults --agent-instructions none`.

---

## 2. Phân Rã & Tạo Task Trên `Backlog.md`
- **Luôn dùng `backlog` CLI + `--plain`** (tuyệt đối không sửa tay file trong `backlog/tasks/*.md` và không chạy `npx backlog`).
- Chia thành các task nhỏ, độc lập hoặc có thứ tự rõ ràng (tuần tự hay song song do phụ thuộc quyết định):
  ```bash
  backlog task create "<Title>" \
    -d "<Mục tiêu, phạm vi, file/domain liên quan>" \
    --ac "<Tiêu chí nghiệm thu 1>" \
    --ac "<Tiêu chí nghiệm thu 2>" \
    --dep "<TASK-ID nếu phụ thuộc>" \
    -l "<domain>" --priority medium --plain
  ```
- Báo ngắn gọn cho chủ sở hữu: **tổng số task**, **thứ tự chạy**, và **tất cả đang ở `To Do`** (hoặc chạy ngay nếu chủ sở hữu đã cho phép tự triển khai).

---

## 3. Vòng Đời Điều Phối Worker (`orca orchestration`) & Giữ Agent Fix Lỗi

### A. Giao task cho Worker
1. Trước khi giao task `<ID>`, chuyển trạng thái trên `Backlog.md`:
   ```bash
   backlog task edit <ID> -s "In Progress" -a @<worker> --plain
   ```
2. Khởi chạy worker có giám sát trên đúng workspace dự án với **`--keep-open`** để giữ lại agent cùng ngữ cảnh sau khi báo xong (phục vụ bước review & fix ngay nếu cần):
   ```bash
   orca orchestration worker-start \
     --environment local \
     --worktree "<selector-của-repo>" \
     --agent antigravity \
     --keep-open \
     --task-title "<ID>: <Title>" \
     --spec-file "<path/to/spec.md>"
   ```
   *(Hoặc tái sử dụng `--terminal <handle>` nếu chủ sở hữu muốn chạy tuần tự trên một worker đang mở. Nếu chạy từ chat Bot có item, gắn thêm `--item <n>`.)*
3. Kết thúc lượt và chờ Orca đánh thức khi có `worker_done` (không poll).

### B. Review & Phản hồi ngược về đúng Agent
1. Khi worker báo `worker_done`, thực hiện review độc lập theo `skills/pr-auto-orchestration/SKILL.md` (local diff / `ocr delegate` hoặc `watch-pr` nếu đã mở PR).
2. **Nếu chưa pass hoặc phát hiện lỗi tiềm ẩn:**
   - **Không** đánh dấu `Done` và **không** tạo worker mới làm lại từ đầu.
   - Ghi chi tiết lỗi vào `Backlog.md` (giữ ở `In Progress` và gắn label `needs-fix`, trừ khi repo đã cấu hình cột trạng thái riêng trong `backlog/config.yml`):
     ```bash
     backlog task edit <ID> --add-label needs-fix --append-notes $'Review Round <k>:\n- <file:line>: <lỗi / rủi ro>' --plain
     ```
   - Gửi trực tiếp danh sách lỗi cho **chính worker đó** bằng `dispatch_id` của nó:
     ```bash
     orca orchestration send --to dispatch:<dispatch_id> --subject "Fix review findings for <ID>" --body-file "<path/to/feedback.md>"
     ```
   - Tối đa **3 vòng auto-fix**. Nếu sau 3 vòng vẫn chưa đạt: gắn `--add-label blocked` + ghi nguyên nhân vào `--append-notes`, giữ nguyên worker/báo cáo ngay cho chủ sở hữu.

### C. Hoàn tất Task & Chuyển Task Kế Tiếp
- Chỉ khi verify (`runbook.md` / test) pass và review đạt `[LGTM]`:
  1. Đóng task trên `Backlog.md` (gỡ label `needs-fix` nếu có, tích đủ các `--check-ac` đã kiểm chứng):
     ```bash
     backlog task edit <ID> --remove-label needs-fix --check-ac 1 --check-ac 2 --final-summary "<Tóm tắt thay đổi & lệnh kiểm thử đã pass>" -s "Done" --plain
     ```
  2. Giải phóng worker (`orca orchestration worker-release --dispatch <dispatch_id>`) nếu không dùng tiếp, rồi chuyển sang task tiếp theo.
  3. Tổng hợp tiến độ cuối lượt từ `backlog task list --plain` (số task `To Do`, `In Progress`, `Done`, và task có label `needs-fix`/`blocked`).

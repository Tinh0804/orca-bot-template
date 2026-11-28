# Orchestration & GitHub Event-Driven Automation SOP

Quy trình chuẩn áp dụng cho Zip khi điều phối các dự án (đặc biệt `vidzflow` và `score-up`):

## 1. Nguyên tắc điều phối cốt lõi
- **Tái sử dụng tài nguyên đang mở:** Chỉ gửi việc cho các agent/terminal/workspace đang mở sẵn (`orca worktree ps` / `orca terminal list`), không tự ý tạo worktree mới hay mở cửa sổ agent thừa.
- **Event-Driven thay cho Polling:**
  - Khi worker chưa mở PR: có thể dùng tối đa 1 timer `--once --by` để kiểm tra terminal hoàn thành task.
  - Ngay khi worker mở PR trên repo đã kết nối Orca GitHub App (như `manhhuy140805/vidzflow`): **không dùng cron `* * * * *` hay timer lặp** để poll PR/CI. Dùng ngay:
    ```bash
    orca automations watch-pr <owner/repo#n> --bot Zip --prompt "..."
    ```
  - Lưu trạng thái vào Item (`orca bot item set <n> --status waiting --note "Chờ watch-pr ..."`).

## 2. Automations toàn cục đã kích hoạt
1. **Auto-Review PR Mới (VidzFlow)** (`github.pr_opened` với `in=manhhuy140805/vidzflow from=me`, `--runs-in new --results-to thread`):
   - Tự thức dậy khi PR mới được mở (kể cả từ bạn hoặc worker).
   - Review diff theo ràng buộc dự án (Modular Monolith, SQLite on-disk WAL, 2GB RAM, ADR-OM-01, RESTful API, tests và cập nhật trạng thái qua Backlog.md, không yêu cầu cập nhật docs/TASK_REPORTS.md).
   - Trả lời trực tiếp bằng `orca bot reply` (`--note path:line:text`), phân loại `[BLOCKING]` / `[NIT]` / `[LGTM]`.
   - Nếu có `[BLOCKING]`, báo ngay về chat điều phối `vidzflow` (`0528b169-12fb-4a2b-9444-8893efd48513`).
2. **VidzFlow CI Failure Watcher** (`github.ci_failed` với `in=manhhuy140805/vidzflow`, `--runs-in chat:0528b169-12fb-4a2b-9444-8893efd48513`):
   - Tự thức dậy khi có check/workflow fail (kể cả trên `main` hay PR chưa gắn `watch-pr`), đọc log qua `gh run view --log-failed` và đẩy fix về terminal đang mở sẵn.

## 3. Quy tắc Vòng lặp Review & Merge Loop Bắt buộc (Strict Review Loop)
- **CẤM MERGE SỚM:** Tuyệt đối không được merge chỉ vì thấy CI xanh khi bot review chưa nộp báo cáo đánh giá lên PR.
- **Định dạng báo cáo Bot Review (Ngắn gọn, súc tích, đủ để worker agent xử lý):**
  Tuyệt đối không viết văn mẫu dài dòng. Báo cáo review chuẩn chỉ cần 4-5 mục ngắn gọn:
  1. **Verdict:** `[LGTM]` hoặc `[CHANGES_REQUESTED]` / `[BLOCKING]`
  2. **What changed:** 2-4 bullet points kèm đường dẫn file (`path/to/file.ts: tóm tắt ngắn gọn`).
  3. **Verification:** Tóm tắt nhanh kết quả tests (e.g. `12/12 tests pass, lint & tsc pass, CI green`).
  4. **Action items (nếu có lỗi):** Chỉ rõ `file:line`, lỗi gì, cách sửa cụ thể để worker đọc là fix được ngay (nếu pass ghi `0 blocking issues`).
  5. **Merge danger:** Two-way door, blast radius ngắn gọn.
- **Tiêu chuẩn kiểm tra trước khi merge:**
  1. Phải có ít nhất 1 review chính thức từ bot review trên PR (`gh pr view --json reviews`).
  2. Nếu bot review có comment hoặc yêu cầu sửa:
     - Coordinator gửi feedback review vào terminal của worker.
     - Worker tiến hành sửa code (hoặc phản biện kỹ thuật bằng dẫn chứng codebase nếu bot hiểu sai/sai spec).
     - Worker commit và push lên PR.
     - Bot review chạy lại trên commit mới.
     - Vòng lặp phản biện/sửa lỗi tiếp diễn cho đến khi bot review ra kết luận `[LGTM]` và không còn bất kỳ unresolved thread nào.
  3. Cả 3 điều kiện sau phải đồng thời thỏa mãn:
     - Bot review đã hoàn tất và kết luận chính thức `[LGTM]`.
     - 0 unresolved review threads trên PR.
     - 100% CI checks xanh (`SUCCESS`).
  4. Sau khi đủ 3 điều kiện trên:
     - Với `vidzflow`: tự động squash-merge vào main, đóng Item, ghi journal và dispatch task tiếp theo.
     - Với repo khác: báo cáo sẵn sàng merge để chủ sở hữu quyết định.

## 4. Tối ưu Quota AI & Vòng đời Phiên Chat (Giảm 80% Token tiêu thụ)
1. **Self-contained Worker PR Lifecycle:**
   - Khi giao task cho terminal worker, quy định rõ: Worker tự chịu trách nhiệm toàn bộ vòng đời PR (code $\rightarrow$ test $\rightarrow$ commit push $\rightarrow$ tự theo dõi CI & bot review $\rightarrow$ báo cáo kết quả hoàn tất).
   - Coordinator không dùng timer polling lặp lại trong chat chính để đọc terminal của worker.
2. **Cô lập Automation vào phiên độc lập (`--chat new` / Ephemeral runs):**
   - Mọi automation theo dõi/kiểm tra nếu cần tạo đều chạy ở chế độ `--chat new` hoặc chạy nền riêng.
   - Tránh tuyệt đối việc trỏ automation về chat điều phối chính (`runs in: this chat`), ngăn chặn việc lịch sử chat phình to vô hạn.
3. **Tinh gọn lệnh kiểm tra (Zero-overhead inspection):**
   - TUYỆT ĐỐI KHÔNG dùng `orca terminal read --screen` (ngốn 3.000–5.000 tokens kèm bảng ANSI escape).
   - Thay thế 100% bằng: `gh pr view <n> --json state,mergeable,title,url` (~50 tokens), `gh pr checks <n>`, hoặc `orca terminal read --limit 5` khi thực sự cần đọc dòng cuối.
4. **Cơ chế nén Context định kỳ (`/compact` & `new-chat`):**
   - Khi phiên chat đạt trên 50 turns hoặc tích lũy > 100k tokens, Coordinator chủ động đề xuất chủ sở hữu dùng lệnh `/compact`.
   - Sau khi kết thúc trọn vẹn một mốc Milestone lớn (mọi PR đã squash-merge, trạng thái đã ghi vào Backlog.md và journal), khuyến nghị khởi động phiên chat mới (`orca bot new-chat`) để reset chi phí turn từ 200k tokens về mức 3k tokens.

# Debugging & Worker Recovery SOP

Đọc file này khi gặp bug khó tái hiện, CI fail kéo dài, hoặc khi một Orca worker dừng bất thường (`lost`, `exited`, `escalation`).

---

## 1. Quy Trình Debug Code (Chống Sửa Mò)
1. **Reproduce trước khi sửa:** Xác định đúng lệnh chạy, input tối thiểu và log lỗi/stack trace thực tế. Nếu chưa tái hiện được, thu thập thêm bằng chứng thay vì đoán và sửa nhiều file cùng lúc.
2. **Khoanh vùng nguyên nhân gốc (Root Cause):** Trace từ triệu chứng ngược về điểm phát sinh dữ liệu/trạng thái sai; kiểm tra thay đổi gần nhất (`git log -n 5`, `git diff`) và `.agent/memory/decisions.md` của dự án.
3. **Sửa tối thiểu + Regression Test:** Sửa đúng nguyên nhân gốc với diff nhỏ nhất có thể; thêm hoặc cập nhật test tái hiện lỗi (fail trước khi sửa, pass sau khi sửa).
4. **Verify đầy đủ sau lần sửa cuối:** Chạy lại toàn bộ check liên quan trong `.agent/instructions/runbook.md` và đọc output thực. Nếu sau 2–3 lần giả thuyết không khớp, dừng lại tổng hợp những gì đã loại trừ và hỏi chủ sở hữu.

---

## 2. Khôi Phục Orca Worker Bị Lỗi / Treo
Khi nhận `escalation` với `stopReason` từ `orca orchestration`:
1. **Kiểm tra trạng thái thật trước khi hành động:**
   ```bash
   orca orchestration worker-show --dispatch <dispatch_id>
   orca orchestration worker-read --dispatch <dispatch_id>
   ```
2. **Xử lý theo từng trạng thái:**
   - **`lost` / `unverifiable`:** Worker gốc có thể vẫn đang chạy; **TUYỆT ĐỐI KHÔNG** tự ý tạo worker thứ hai trên cùng workspace/file. Báo trạng thái không xác định cho chủ sở hữu hoặc chờ xác nhận dừng hẳn.
   - **`exited` (đã xác nhận thoát):** Kiểm tra `git status` trên worktree của worker xem có sửa dở dang không. Nếu cần chạy lại cùng task, dùng `--retry-of <dispatch_id>` (hoặc dừng gọn bằng `worker-stop` trước khi khởi động lại).
   - **Worker chờ quyền hoặc tắc giữa chừng:** Gửi chỉ dẫn ngắn gọn qua `orca orchestration send --to dispatch:<dispatch_id>` thay vì tạo worker mới.
3. **Dọn tài nguyên:** Luôn chạy `orca orchestration worker-release --dispatch <dispatch_id>` khi worker đã xong hoặc bị hủy để không giữ terminal/worktree treo.

---

## 3. Kiểm Tra Trước Khi Push / Bàn Giao
- Chạy `git status -sb` và `git diff --stat` để chắc chắn không còn file tạm, log debug, secrets (`.env*`), hoặc artifact nặng ngoài ý muốn.
- Kiểm tra `.gitignore` nếu task tạo ra thư mục build/output mới.

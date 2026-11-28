# Tối ưu Hóa Quota AI & Vòng đời Phiên Chat (AGY & Orca)

Tài liệu này trình bày các nguyên tắc và giải pháp thực chiến giúp tối ưu hóa chi phí token và quản lý vòng đời phiên làm việc giữa **Orca Bot (Zip)** và **Antigravity (AGY)**, tiết kiệm **tới 80% Quota AI**.

---

## 1. Cơ chế Tiêu thụ Token Giữa Orca Bot và AGY

Khi Orca Bot (Coordinator) điều phối các terminal chạy AGY (Worker), token tiêu thụ chủ yếu phát sinh từ hai nguồn:
1. **Context Accumulation trong Cửa sổ Chat Chính:**
   - Phiên chat của Bot kéo dài qua nhiều lượt giao tiếp khiến lịch sử prompt ngày càng lớn.
   - Cache tokens của các lượt trước chiếm tới ~96% chi phí token.
2. **Kiểm tra Terminal Quá Mức (Terminal Inspection Overhead):**
   - Lệnh `orca terminal read --screen` in toàn bộ màn hình ANSI (3.000 – 5.000 tokens mỗi lần).
   - Nếu thăm dò (polling) lặp đi lặp lại, chi phí token sẽ tăng đột biến mà không mang lại giá trị kỹ thuật.

---

## 2. Bốn Giải pháp Tối ưu Hóa Quota Cốt lõi

```mermaid
flowchart LR
    G1["1. Self-contained<br/>Worker Lifecycle"] --> Save["Tiết kiệm 80%<br/>Token Quota"]
    G2["2. Ephemeral Automations<br/>(--chat new)"] --> Save
    G3["3. Lightweight Inspection<br/>(gh pr view / limit)"] --> Save
    G4["4. Session Reset<br/>(/compact & new-chat)"] --> Save
```

### 2.1. Giải pháp 1: Self-contained Worker PR Lifecycle
- Khi giao việc cho terminal chạy AGY, bản spec quy định rõ: **Worker tự chịu trách nhiệm toàn bộ vòng đời Pull Request**.
- Worker AGY tự viết code, chạy test, sửa lỗi, commit, mở PR và theo dõi kết quả.
- Orca Bot không cần chạy timer lặp để đọc terminal của worker.

### 2.2. Giải pháp 2: Cô lập Tác vụ nền vào Phiên Độc lập (`--chat new`)
- Mọi automation chạy ngầm hoặc kiểm tra định kỳ không được chạy trực tiếp trong cửa sổ chat chính của chủ sở hữu.
- Sử dụng cờ `--runs-in new` hoặc `--chat new`:
  ```bash
  orca automations create --name "PR Watcher" --runs-in new ...
  ```
- Giúp phiên chat điều phối chính luôn giữ được kích thước nhỏ gọn.

### 2.3. Giải pháp 3: Giám sát Trạng thái Siêu nhẹ (Zero-Overhead Inspection)
- **Tuyệt đối không dùng:** `orca terminal read --screen`.
- **Thay thế bằng:**
  - `gh pr view <n> --json state,mergeable,title,url` (~50 tokens).
  - `gh pr checks <n>` (~100 tokens).
  - Chỉ đọc 5 dòng cuối cùng khi cần xác nhận lệnh hoàn tất:
    ```bash
    orca terminal read --terminal <id> --limit 5
    ```

### 2.4. Giải pháp 4: Nén Ngữ cảnh (`/compact`) và Làm mới Phiên (`new-chat`)

#### Khi nào dùng `/compact`?
- Khi chỉ số sử dụng ngữ cảnh hiển thị trên thanh statusline của AGY vượt mức **70%** hoặc sau khoảng 40–50 turns.
- Lệnh `/compact` sẽ cô đọng toàn bộ lịch sử thành bản tóm tắt ngắn, giải phóng không gian cho các lượt suy luận tiếp theo.

#### Khi nào dùng `orca bot new-chat`?
- Sau khi hoàn thành một cụm tính năng hoặc milestone lớn (các PR đã được squash-merge, trạng thái đã lưu vào memory).
- Lệnh `new-chat` kết thúc phiên cũ và mở phiên mới tinh tươm, đưa chi phí mỗi turn từ **200.000 tokens** trở về mức cơ bản **3.000 tokens**.

# Tối ưu Hóa Quota AI & Vòng đời Phiên Chat (Best Practices)

Tài liệu này tổng kết các nguyên nhân gây lãng phí token và trình bày chi tiết **4 giải pháp tối ưu hóa Quota AI** đã được kiểm chứng trong môi trường sản xuất, giúp tiết kiệm **tới 80% chi phí token** và giải phóng tài nguyên hệ thống.

---

## 1. Phân tích Nguyên nhân Lãng phí Token (Root Cause Analysis)

Qua dữ liệu thống kê thực tế trong 24 giờ (~1.075 tỷ tokens) và 2 giờ làm việc cao điểm (~95.4 triệu tokens), cơ cấu tiêu thụ token được phân bổ như sau:

| Đối tượng | Tỷ lệ Tiêu thụ | Hành vi chính | Vấn đề Token |
| :--- | :--- | :--- | :--- |
| **Coordinator (Zip)** | **42.5%** | Nhận lệnh, kiểm tra terminal, điều phối PR | Tích lũy context phiên chat dài, lặp lại cache ~96% |
| **Worker 2 (Terminal)** | **26.15%** | Lập trình tính năng, viết test, fix code | Đọc file lớn, chạy test lặp lại |
| **Worker 1 (Terminal)** | **19.26%** | Lập trình tính năng song song | Đọc file, typecheck, build |
| **Bot Reviewers** | **6.24%** | Đọc diff PR, nhận xét review | Chạy độc lập trên từng PR |
| **Các Agent khác** | **5.85%** | Tra cứu tài liệu, kiểm tra CI | Phân tán |

### Vấn đề Cốt lõi của Coordinator:
- Khi một phiên chat kéo dài qua nhiều chục turn, toàn bộ lịch sử trò chuyện (bao gồm cả output của các lệnh terminal) được gửi lại cho mô hình AI trong mỗi turn tiếp theo.
- Lệnh `orca terminal read --screen` in ra toàn bộ màn hình ANSI (3.000 – 5.000 tokens mỗi lần chạy). Nếu chạy polling mỗi 2 phút, chỉ riêng việc "nhìn terminal" đã tiêu tốn hàng chục triệu tokens lãng phí!

---

## 2. Bốn Giải pháp Tối ưu Quota Lõi (The 4 Pillars)

```mermaid
flowchart LR
    P1["1. Self-contained<br/>Worker Lifecycle"] --> SaveToken["Giảm 80%<br/>Chi phí Token"]
    P2["2. Ephemeral Runs<br/>(--chat new)"] --> SaveToken
    P3["3. Zero-Overhead<br/>Status Inspection"] --> SaveToken
    P4["4. Session Lifecycle<br/>(/compact & new-chat)"] --> SaveToken
```

### Giải pháp 1: Self-contained Worker PR Lifecycle
- **Quy tắc:** Khi Coordinator giao việc cho Worker Terminal, bản spec phải nêu rõ: **Worker tự chịu trách nhiệm toàn bộ vòng đời của Pull Request.**
- **Quy trình:**
  `Code -> Unit Test -> Commit & Push -> Mở PR -> Tự xem CI -> Tự xem Bot Review -> Báo cáo khi hoàn tất`.
- **Hiệu quả:** Loại bỏ hoàn toàn nhu cầu Coordinator phải "ngồi canh" hay liên tục hỏi thăm tiến độ của worker.

---

### Giải pháp 2: Cô lập Automation vào Phiên Độc lập (`--chat new`)
- **Quy tắc:** Mọi tác vụ kiểm tra định kỳ hoặc watcher (ví dụ kiểm tra build ngầm, dọn dẹp tạm thời) không được chạy trực tiếp trong cửa sổ chat chính.
- **Cách thực hiện:** Khi tạo automation hoặc điều phối sang bot khác, luôn kèm cờ `--chat new`:
  ```bash
  orca automations create --name "Ephemeral Task" --runs-in new ...
  ```
- **Hiệu quả:** Giữ cho cửa sổ Chat chính của chủ sở hữu luôn gọn nhẹ, sạch sẽ, không bị phình to context.

---

### Giải pháp 3: Giám sát Siêu nhẹ (Zero-Overhead Status Inspection)
- **CẤM TUYỆT ĐỐI:** `orca terminal read --screen` (ngốn 3.000–5.000 tokens kèm bảng mã escape ANSI).
- **THAY THẾ 100% BẰNG:**
  1. `gh pr view <n> --json state,mergeable,title,url` (**~50 tokens**, cấu trúc JSON súc tích).
  2. `gh pr checks <n>` (**~100 tokens** để biết chính xác check nào pass/fail).
  3. Khi thực sự cần đọc terminal của worker, chỉ đọc dòng cuối cùng:
     ```bash
     orca terminal read --limit 5
     ```
- **Hiệu quả:** Tiết kiệm hàng triệu tokens cho mỗi vòng kiểm tra PR.

---

### Giải pháp 4: Quản lý Vòng đời Phiên Chat (`/compact` & `new-chat`)

#### Khi nào sử dụng `/compact`?
- Khi phiên chat đạt **trên 40–50 turns** hoặc khi chỉ số Context Gauge trên statusline vượt ngưỡng **70%**.
- Lệnh `/compact` sẽ tóm tắt toàn bộ lịch sử thành bản summary ngắn gọn, giải phóng tới 80% dung lượng cửa sổ ngữ cảnh hiện tại.

#### Khi nào sử dụng `orca bot new-chat`?
- Sau khi đã hoàn tất trọn vẹn một mốc Milestone lớn (mọi PR đã được squash-merge vào `main`, kết quả đã ghi vào `Backlog.md` và `memory/journal/YYYY-MM.md`).
- Lệnh `new-chat` kết thúc phiên làm việc cũ (vẫn lưu trong lịch sử) và mở ra phiên làm việc mới tinh tươm.
- Chi phí mỗi turn giảm ngay lập tức từ **200.000 tokens** xuống còn **3.000 tokens**!

---

## 3. Bảng Kiểm Tra Thực Hành Nhanh (Quick Checklist)

- [ ] Worker terminal tự quản lý vòng đời PR từ lúc code tới lúc mergeable.
- [ ] Không có cron loop `* * * * *` đọc PR; 100% dùng `watch-pr` event-driven.
- [ ] Không dùng `terminal read --screen`; ưu tiên `gh pr view --json`.
- [ ] Kiểm tra thanh statusline `ctx XX%`: Chạy `/compact` khi > 70%.
- [ ] Mở phiên chat mới bằng `new-chat` sau mỗi đợt milestone.

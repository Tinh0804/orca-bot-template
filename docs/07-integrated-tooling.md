# Hướng dẫn Hệ sinh thái Tooling Tích hợp

Hệ thống AGY và Orca Bot kết hợp nhiều công cụ dòng lệnh chuyên dụng để giải quyết triệt để các bài toán thường gặp: tra cứu tài liệu mới, quản lý nhiệm vụ dự án theo thời gian thực và đồng bộ hóa ký ức.

---

## 1. Context7 CLI (`ctx7`) - Tra cứu Tài liệu Chuẩn xác

### 1.1. Vấn đề giải quyết:
Các mô hình AI thường gặp hiện tượng suy diễn sai lệch (hallucination) đối với các thư viện vừa cập nhật phiên bản lớn (ví dụ Next.js 15+, Tailwind v4, Prisma 6, NestJS 11).

`ctx7` giải quyết triệt để bằng cách tra cứu trực tiếp tài liệu chính thống từ nguồn đã được đánh chỉ mục.

### 1.2. Cách thức sử dụng:
1. **Tìm kiếm thư viện:**
   ```bash
   npx ctx7@latest library <tên_thư_viện> "<từ khóa tra cứu>"
   ```
   *Ví dụ:* `npx ctx7@latest library "Next.js" "server actions form handling"`
   Kết quả trả về ID dạng `/org/project` (ví dụ `/vercel/next.js`).

2. **Lấy tài liệu chính xác:**
   ```bash
   npx ctx7@latest docs <library_id> "<chủ đề cụ thể>"
   ```
   *Ví dụ:* `npx ctx7@latest docs /vercel/next.js "server actions"`

### 1.3. Quy tắc ứng dụng cho Agent:
- Chỉ tra cứu tối đa 3 lần cho mỗi câu hỏi để tránh lãng phí thời gian và token.
- Không gửi thông tin nhạy cảm (API keys, passwords) trong truy vấn `ctx7`.

---

## 2. Backlog CLI (`Backlog.md` v1.57.4) - Quản lý Nhiệm vụ Phân tán

### 2.1. Triết lý Thiết kế:
Thay vì phụ thuộc vào các file markdown mô tả kế hoạch cồng kềnh dễ outdate hoặc các hệ thống Jira/Linear phức tạp cho các tác vụ nội bộ của repository, hệ thống sử dụng **Backlog.md**:
- Toàn bộ task board được lưu trữ ngay trong file `Backlog.md` tại gốc repo.
- Được đồng bộ và kiểm soát phiên bản qua Git (`git commit`).
- Định dạng task chuẩn hóa: `TASK-XXX: Tên task`.

### 2.2. Các Lệnh Thao tác Thường dùng:

```bash
# Xem danh sách task dạng bảng
npx backlog.md@1.57.4 board

# Xem chi tiết một task
npx backlog.md@1.57.4 task TASK-001

# Đổi trạng thái task (To Do -> In Progress -> Done)
npx backlog.md@1.57.4 status TASK-001 in-progress
npx backlog.md@1.57.4 status TASK-001 done

# Tạo task mới trực tiếp từ CLI
npx backlog.md@1.57.4 add "Tên task mới" --description "Mô tả chi tiết" --priority high
```

### 2.3. Lợi ích đối với Agent:
- Worker Agent tự cập nhật trạng thái `TASK-XXX` sang `in-progress` khi bắt đầu code và sang `done` khi mở PR.
- Coordinator Zip kiểm tra tiến độ trực tiếp từ `Backlog.md` mà không cần hỏi người dùng.

---

## 3. Quản lý Bộ nhớ Ngữ cảnh (Supermemory & Claude-Mem)

### 3.1. Supermemory
- Tích hợp qua Skill `supermemory-status`.
- Lưu trữ các bài học (lessons learned), kiến trúc đặc thù và sở thích của chủ sở hữu qua các dự án khác nhau.

### 3.2. Claude-Mem MCP
- Được cấu hình trong `~/.gemini/config/mcp_config.json`.
- Chạy như một tiến trình daemon nền (`mcp-server.cjs`).
- Tự động trích xuất ngữ cảnh liên quan và cung cấp cho AGY trước mỗi lần suy luận thông qua hook `PreInvocation`.

---

## 4. GitHub CLI (`gh`) - Tự động hóa Pipeline

Orca Bot sử dụng triệt để `gh` để điều khiển GitHub:

```bash
# Đọc thông tin PR siêu nhẹ (JSON format)
gh pr view 72 --json state,mergeable,title,url

# Kiểm tra trạng thái CI checks
gh pr checks 72

# Đọc log chi tiết của một check thất bại
gh run view <run_id> --log-failed

# Tự động squash-merge khi đủ điều kiện
gh pr merge 72 --squash --delete-branch
```
Lệnh định dạng JSON giúp giảm tới **98% lượng token** so với việc in toàn bộ giao diện HTML hoặc văn bản thô vào context của Agent.

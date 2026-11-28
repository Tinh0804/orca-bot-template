# [TASK-ID]: [Tiêu đề Tác vụ Ngắn gọn & Rõ ràng]

> **Template Tracer-Bullet Ticket Chuẩn Matt Pocock (`mattpocock/skills`)**  
> Dùng khi điều phối tác vụ từ Orca Coordinator (Zip) sang Worker Terminal (AGY) hoặc quản lý công việc trong `Backlog.md` / Linear / GitHub Issues.

---

## 1. Thông tin Chung (Metadata & Blocking Edges)

| Trường | Giá trị |
| :--- | :--- |
| **Ticket ID** | `[Mxx-Tyy]` hoặc `[TASK-xxx]` |
| **Loại tác vụ** | `[Feature / Bugfix / Refactor / Performance / Security]` |
| **Mức độ ưu tiên** | `[P0 - Critical / P1 - High / P2 - Medium / P3 - Low]` |
| **Bị chặn bởi (Blocked by)** | `[None hoặc TASK-ID mà ticket này phụ thuộc vào]` |
| **Chặn các task (Blocks)** | `[None hoặc TASK-ID bị chặn nếu task này chưa xong]` |
| **Mô-đun ảnh hưởng** | `[e.g., src/audio, apps/web/src/features/exam, v.v.]` |
| **Branch mục tiêu** | `main` (hoặc `staging`) |
| **Branch làm việc** | `feat/[tên-ngắn-gọn]` hoặc `fix/[tên-ngắn-gọn]` |
| **Worker phân công** | `[Terminal ID hoặc Workspace Name, e.g. term-1]` |

---

## 2. Bối cảnh & Mục tiêu (Context & Objectives)

### 2.1. Vấn đề cần giải quyết (Problem Statement)
*Mô tả ngắn gọn trạng thái hiện tại của hệ thống, lỗi phát sinh hoặc tính năng đang thiếu.*

### 2.2. Mục tiêu đạt được (Business Goal)
*Mô tả kết quả mong muốn sau khi hoàn thành task này. Ai sẽ hưởng lợi và cải thiện điều gì?*

---

## 3. Ràng buộc Kỹ thuật & Kiến trúc (Technical Constraints)

Agent thực thi **BẮT BUỘC** tuân thủ các quy chuẩn sau:
- **Kiến trúc Hệ thống:** `[e.g., Modular Monolith / Microservices / Next.js App Router]`
- **Chuẩn đặt tên API Endpoint:**
  - Sử dụng danh từ số nhiều, lowercase kebab-case (ví dụ: `/study-modules/:id/questions`).
  - Không dùng động từ trong URI; phân cấp tối đa 2–3 tầng.
  - Sử dụng đúng HTTP Method (`GET`, `POST`, `PUT`, `PATCH`, `DELETE`).
- **Cơ sở dữ liệu & I/O:** `[e.g., SQLite WAL mode - không giữ lock lâu; Prisma / TypeORM migration chuẩn]`
- **Tài nguyên & Bộ nhớ:** `[e.g., Không vượt quá 512MB RAM khi xử lý stream/buffer]`
- **Thư viện bên thứ ba:** Tra cứu tài liệu mới nhất qua `ctx7` trước khi sử dụng.

---

## 4. Phạm vi File Cần Thay đổi (File Scope Manifest)

### Files tạo mới:
- `[path/to/new-file.ts]` - *Mục đích file*
- `[path/to/new-file.spec.ts]` - *Unit tests tương ứng*

### Files chỉnh sửa:
- `[path/to/existing-file.ts]` - *Nội dung cần cập nhật hoặc mở rộng*

### Files TUYỆT ĐỐI KHÔNG ĐƯỢC ĐỘNG VÀO (Out of bounds):
- `[path/to/core-config.ts]` - *Tránh gây breaking change hoặc conflict ngoài ý muốn*

---

## 5. Quy trình Triển khai Chi tiết (Step-by-step Implementation)

Tuân thủ phương pháp **Test-Driven Development (TDD)**:

### Bước 1: Khai báo Types, Interfaces & DTOs
- Định nghĩa các interface đầu vào/đầu ra rõ ràng, có validation (Zod / class-validator).
```typescript
export interface ExampleRequestDto {
  // Thêm các trường dữ liệu ở đây
}
```

### Bước 2: Viết Unit Test sơ bộ (Red Phase)
- Viết test case mô tả các hành vi mong muốn trước khi viết logic thực thi:
  - Case 1: Xử lý thành công với dữ liệu hợp lệ.
  - Case 2: Báo lỗi khi thiếu tham số bắt buộc.
  - Case 3: Xử lý fallback khi service ngoài gián đoạn.

### Bước 3: Triển khai Logic Cốt lõi (Green Phase)
- Viết code xử lý trong Service/Provider.
- Đảm bảo clean code, xử lý ngoại lệ (try-catch đầy đủ, log có ngữ cảnh).

### Bước 4: Tích hợp Controller / UI / Route Handlers
- Kết nối logic vào router hoặc component UI tương ứng.
- Đảm bảo các middleware xác thực (AuthGuard, RolesGuard) được gắn đúng.

---

## 6. Tiêu chí Nghiệm thu & Kiểm tra Hai Trục (`/code-review`)

Worker tự thực hiện rà soát theo chuẩn `/code-review` của Matt Pocock trên 2 trục:
1. **Trục Tiêu chuẩn (Standards):** Linting, Typecheck, Clean Code, bảo mật.
2. **Trục Nghiệm thu (Spec):** 100% tiêu chí nghiệp vụ (Acceptance Criteria) được thỏa mãn.

Tác vụ chỉ được coi là hoàn tất khi **toàn bộ** các lệnh sau chạy thành công:

```bash
# 1. Kiểm tra Typecheck (0 lỗi TypeScript)
npm run typecheck

# 2. Kiểm tra Linting & Định dạng code (0 warning/error)
npm run lint

# 3. Chạy Unit Tests của mô-đun (100% pass)
npm run test -- [path/to/test-file.spec.ts]

# 4. Kiểm tra Build tổng thể
npm run build
```

---

## 7. Quy tắc Vòng đời PR Chuẩn Matt Pocock (`/pr`)

Worker Terminal sau khi code xong có trách nhiệm **làm chủ toàn bộ vòng đời của Pull Request**:

1. **Git Commit:** Tuân thủ Conventional Commits:
   - Format: `feat(scope): mô tả ngắn gọn` hoặc `fix(scope): mô tả ngắn gọn`
   - Ví dụ: `feat(audio): implement zero-cost tts strategy router (M10-T04)`
2. **Mở Pull Request theo Chuẩn `/pr`:**
   - Cung cấp bằng chứng Before / After (log kiểm thử hoặc ảnh chụp UI).
   - Nêu rõ quyết định rủi ro: **Two-Way Door** (an toàn để merge ngay) hay **One-Way Door** (ảnh hưởng dữ liệu).
   ```bash
   gh pr create --title "feat(scope): [Tên task]" --body "..."
   ```
3. **Tự Theo dõi CI & Bot Review:**
   - Worker tự theo dõi trạng thái CI (`gh pr checks`).
   - Nếu CI fail hoặc Bot Review yêu cầu sửa đổi (`[CHANGES_REQUESTED]`): Worker tự sửa lỗi, commit và push lên PR.
4. **Báo cáo Hoàn tất:**
   - Chỉ thông báo cho Coordinator/Chủ sở hữu khi:
     - 100% CI Checks xanh (`SUCCESS`).
     - Bot Review nộp kết luận `[LGTM]`.
     - 0 unresolved review threads.

---

## 8. Đánh giá Rủi ro (Blast Radius & Rollback)
- **Độ an toàn:** `[Two-way door (dễ revert) / One-way door (cần migration database)]`
- **Phương án Rollback:** `[e.g., git revert commit, migration revert script]`

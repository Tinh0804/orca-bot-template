# M10-T04: Zero-Cost TTS Strategy Router & Audio Upload

> **Ví dụ Mẫu Thực tế (Sample Tracer-Bullet Ticket Chuẩn Matt Pocock)**  
> Tác vụ triển khai bộ định tuyến chuyển đổi văn bản thành giọng nói chi phí 0 đồng kèm tính năng tải tệp âm thanh.

---

## 1. Thông tin Chung (Metadata & Blocking Edges)

| Trường | Giá trị |
| :--- | :--- |
| **Ticket ID** | `M10-T04` (Backlog: `TASK-2`) |
| **Loại tác vụ** | `Feature` |
| **Mức độ ưu tiên** | `P1 - High` |
| **Bị chặn bởi (Blocked by)** | `None` (Tracer-bullet độc lập) |
| **Chặn các task (Blocks)** | `TASK-3` (Tích hợp Audio Player UI) |
| **Mô-đun ảnh hưởng** | `src/audio/` |
| **Branch mục tiêu** | `main` |
| **Branch làm việc** | `feat/audio-tts-strategy-router-m10-t04` |
| **Worker phân công** | `vidzflow-sub-2` |

---

## 2. Bối cảnh & Mục tiêu (Context & Objectives)

### 2.1. Vấn đề cần giải quyết
Hiện tại hệ thống chỉ hỗ trợ gọi rời rạc các TTS Provider (Piper, Kokoro, Edge TTS). Khi một nhà cung cấp gặp sự cố hoặc vượt quá giới hạn thời gian phản hồi, hệ thống thất bại hoàn toàn. Ngoài ra, người dùng chưa có cơ chế tải trực tiếp tệp âm thanh ngoài lên hệ thống.

### 2.2. Mục tiêu đạt được
1. Xây dựng `TtsStrategyRouter` tự động điều phối yêu cầu tổng hợp giọng nói theo thứ tự ưu tiên:
   - **Cấp 1 (Local):** `PiperTTS` (0 VND, xử lý cục bộ siêu nhẹ).
   - **Cấp 2 (Local High-Quality):** `KokoroTTS` (0 VND, giọng tự nhiên).
   - **Cấp 3 (Fallback):** `EdgeTTS` (0 VND, cloud fallback).
2. Xây dựng API tải lên tệp âm thanh trực tiếp (`POST /audio/uploads`) lưu trữ an toàn trong thư mục lưu trữ cục bộ.

---

## 3. Ràng buộc Kỹ thuật & Kiến trúc (Technical Constraints)

- **Kiến trúc:** NestJS Modular Monolith, quản lý dependency injection qua `AudioModule`.
- **Chuẩn đặt tên API Endpoint:**
  - `POST /audio/tts/synthesize`: Yêu cầu tổng hợp giọng nói qua router.
  - `POST /audio/uploads`: Tải lên file âm thanh định dạng `.mp3`, `.wav`, `.m4a` (giới hạn tối đa 25MB).
  - Không đặt tên kiểu `/audio/synthesizeVoice` hay `/audio/uploadFile`.
- **Độ trễ & Fallback:** Nếu provider cục bộ timeout sau 8 giây, tự động chuyển tiếp sang provider kế tiếp mà không trả lỗi `500` về client.
- **Tài nguyên:** Giới hạn xử lý stream audio trong bộ nhớ RAM dưới 200MB.

---

## 4. Phạm vi File Cần Thay đổi (File Scope Manifest)

### Files tạo mới:
- `src/audio/routers/tts-strategy.router.ts`: Lớp Router chiến lược chọn provider.
- `src/audio/routers/tts-strategy.router.spec.ts`: Unit test kiểm thử fallback và retry.
- `src/audio/dto/synthesize-speech.dto.ts`: DTO validate request đầu vào.
- `src/audio/controllers/audio-upload.controller.ts`: Controller xử lý upload file.

### Files chỉnh sửa:
- `src/audio/audio.module.ts`: Đăng ký `TtsStrategyRouter` và export cho các module khác.
- `src/audio/audio.controller.ts`: Bổ sung endpoint `/audio/tts/synthesize`.

### Files TUYỆT ĐỐI KHÔNG ĐƯỢC ĐỘNG VÀO:
- `src/database/*`: Không thay đổi cấu trúc bảng database trong task này.

---

## 5. Quy trình Triển khai Chi tiết (Step-by-step Implementation)

### Bước 1: Khai báo Types & DTO
Tạo `src/audio/dto/synthesize-speech.dto.ts`:
```typescript
import { IsString, IsNotEmpty, IsOptional, IsEnum } from 'class-validator';

export enum TtsPriority {
  PIPER = 'piper',
  KOKORO = 'kokoro',
  EDGE = 'edge',
}

export class SynthesizeSpeechDto {
  @IsString()
  @IsNotEmpty()
  text!: string;

  @IsOptional()
  @IsEnum(TtsPriority)
  preferredProvider?: TtsPriority;
}
```

### Bước 2: Viết Unit Test (TDD)
Tạo `src/audio/routers/tts-strategy.router.spec.ts` kiểm thử:
- Test 1: Gọi thành công qua `PiperTTS` khi service khả dụng.
- Test 2: Tự động fallback sang `EdgeTTS` khi `PiperTTS` ném lỗi timeout.
- Test 3: Trả về exception phù hợp khi toàn bộ 3 provider đều gián đoạn.

### Bước 3: Triển khai Logic Router
Xây dựng `TtsStrategyRouter`:
- Duyệt danh sách provider theo mức độ ưu tiên.
- Ghi nhận metrics thời gian chuyển đổi và kích thước file audio sinh ra.

### Bước 4: Tích hợp API Endpoint & Upload
- Thêm endpoint vào controller, sử dụng `FileInterceptor` của NestJS với whitelist MIME type `audio/*`.

---

## 6. Tiêu chí Nghiệm thu & Lệnh Kiểm tra (Definition of Done)

Trước khi mở PR, Worker phải chạy và đảm bảo 100% pass:

```bash
# 1. Kiểm tra Typecheck
npm run typecheck

# 2. Kiểm tra Lint
npm run lint

# 3. Chạy unit test của module audio
npx jest src/audio/routers/tts-strategy.router.spec.ts

# 4. Kiểm tra Build
npm run build
```

---

## 7. Quy tắc Vòng đời PR của Worker

1. **Commit & Push:**
   ```bash
   git checkout -b feat/audio-tts-strategy-router-m10-t04
   git add .
   git commit -m "feat(audio): implement zero-cost tts strategy router and audio upload (M10-T04)"
   git push origin feat/audio-tts-strategy-router-m10-t04
   ```
2. **Mở Pull Request:**
   ```bash
   gh pr create --title "feat(audio): implement zero-cost tts strategy router (M10-T04)" \
     --body "Implement Zero-Cost TTS Strategy Router (Piper, Kokoro, Edge TTS) and audio upload endpoint. Fixes M10-T04 / TASK-2."
   ```
3. **Tự theo dõi CI & Bot Review:**
   - Worker tự theo dõi kết quả kiểm thử trên GitHub Actions (`gh pr checks`).
   - Đảm bảo nhận verdict `[LGTM]` từ Bot Review và 0 unresolved threads.
4. **Báo cáo Hoàn tất:** Chỉ thông báo hoàn thành sau khi PR đủ điều kiện merge.

---

## 8. Đánh giá Rủi ro
- **Loại thay đổi:** Two-way door (Không thay đổi schema database, an toàn 100% khi revert).
- **Phương án Rollback:** Chạy `git revert <commit_hash>` nếu có lỗi phát sinh trong môi trường runtime.

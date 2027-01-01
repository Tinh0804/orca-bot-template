# Orca Automation Blueprints (Opt-In)

Bộ công thức tự động hoá chạy bằng **`orca automations create`** tận dụng tối đa cơ chế sự kiện (`--on`), cô lập ngữ cảnh (`--runs-in new`) và kiểm tra 0-token (`--precheck`).

> Các automation này là **tùy chọn (opt-in)** — chỉ cài đặt khi bạn đã kết nối GitHub connector trong Orca hoặc đã chọn repo cụ thể để tự động hoá.

---

## Danh sách Blueprint có sẵn

| Preset | Trigger | Chạy ở đâu / Trả kết quả | Tiết kiệm token | Mục đích |
| :--- | :--- | :--- | :--- | :--- |
| **`pr-auto-review`** | `--on "github.pr_opened in=<owner/repo>"` | `--runs-in new` · `--results-to thread` | Event-driven (không polling) | Tự động review PR mới theo chuẩn 5 mục (`ocr` Delegation Mode nếu có), kèm Coverage + Severity + Caller Impact + Prompt Injection Guard. |
| **`ci-failure-triage`** | `--on "github.ci_failed in=<owner/repo>"` | `--runs-in new` · `--results-to chat` | Event-driven (không polling) | Tự lấy log CI bị fail, khoanh vùng root cause, đẩy fix về đúng worker đang mở (tối đa 3 vòng) hoặc báo gọn cho chủ sở hữu. |
| **`daily-backlog-digest`** | `--trigger weekdays --time 09:00` | `--runs-in new` · `--results-to chat` *(hoặc `owner`)* | **`--precheck` (0 token nếu không có việc)** | Tổng hợp ngắn các PR đang mở và task `In Progress` / `needs-fix` / `blocked` trên `Backlog.md` mỗi sáng ngày làm việc. |

---

## Cách cài đặt nhanh (khuyến nghị chạy `--dry-run` trước)

```bash
# 1. Xem trước lệnh sẽ tạo cho Auto PR Review
bash scripts/setup-automation.sh \
  --preset pr-auto-review \
  --bot Bot \
  --repo owner/repo \
  --dry-run

# 2. Cài đặt CI Failure Triage
bash scripts/setup-automation.sh \
  --preset ci-failure-triage \
  --bot Bot \
  --repo owner/repo

# 3. Cài đặt Daily Backlog/PR Digest (có --precheck 0 token)
bash scripts/setup-automation.sh \
  --preset daily-backlog-digest \
  --bot Bot \
  --repo owner/repo \
  --workspace /path/to/your-project \
  --time 09:00 \
  --results-to chat
```

## Tùy chọn phân tầng Model / Effort cho Automation
Vì cả 3 preset đều chạy với `--runs-in new`, bạn có thể gán model/effort nhẹ hơn cho các automation định kỳ hoặc triage mà không ảnh hưởng model chính của Bot:

```bash
bash scripts/setup-automation.sh \
  --preset daily-backlog-digest \
  --bot Bot \
  --workspace /path/to/your-project \
  --agent antigravity \
  --model "<model-id>" \
  --effort low \
  --dry-run
```

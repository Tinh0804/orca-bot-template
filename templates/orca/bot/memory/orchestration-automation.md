# Orchestration & Engineering Automation SOP

Áp dụng cho Orca Coordinator Bot và Worker (`agy` / Orca worker), tối ưu chất lượng đầu ra và tiết kiệm token.

## 1. Phân Luồng Theo Độ Lớn (Tiered Routing)

1. **Tier 1 — Fast Path (Task nhỏ: 1–3 file, đã rõ yêu cầu):**
   - Làm thẳng trong **1 phiên duy nhất** (kiểm tra working tree → đọc code → sửa → chạy lệnh kiểm tra thật của repo → commit/PR nếu cần).
   - Bỏ qua interview dài, lập plan nặng, và **không** tách Bot → Worker.
2. **Tier 2 — Standard Path (Feature vừa trong 1 repo):**
   - Chốt nhanh scope 3–5 gạch đầu dòng → đọc `AGENTS.md` / `.agent/` của repo (nếu có) → code kèm test (`test-driven-development`) → verify thật (`verification-before-completion`) → mở PR.
   - Chỉ chạy review độc lập khi diff lớn hoặc đụng vùng rủi ro cao (auth, migration, public contract).
3. **Tier 3 — Full Orchestration (Task lớn, đa repo FE+BE, hoặc chạy song song):**
   - Làm rõ thiết kế (`brainstorming`) → lấy spec (nếu từ NotebookLM/spec sang `Backlog.md`, đọc `memory/rules/spec-to-backlog.md`) → chia task lên `Backlog.md` → giao Worker có giám sát (`--keep-open` nếu cần giữ lại fix sau review) → review độc lập → `watch-pr` / cập nhật `Backlog.md`.

## 2. Quy Trình Review, PR & Giới Hạn Vòng Lặp

- **Kiểm tra tài khoản `gh`:** Chạy `git remote -v` + `gh auth status` trước khi tạo/xem/merge PR nếu máy đăng nhập nhiều tài khoản GitHub.
- **Review có cấu trúc (ưu tiên `ocr` nếu máy đã cài):**
  - Nếu có `ocr` CLI (`open-code-review`): mặc định dùng **Delegation Mode** (`ocr delegate preview` + `ocr delegate rule` — không cần API key riêng) hoặc **Native Mode** (`ocr review --audience agent`) nếu đã cấu hình provider. Nếu chưa cài `ocr`, review trực tiếp trên git diff theo cùng chuẩn bên dưới.
  - Bắt buộc đảm bảo **Coverage** (`reviewed/total` + lý do file skipped), phân cấp **Severity** (`Critical/High` blocking, `Medium`, `Low`, bỏ qua false positive), chỉ ra **Behavior/Caller Impact**, và **Verify-before-Fix** (đối chiếu code thật trước khi sửa theo comment).
- **Theo dõi theo sự kiện:** Gắn `orca automations watch-pr <owner/repo#n> --bot <bot-name> --prompt "..."`; cấm tạo cron polling.
- **Circuit Breaker:** Tối đa **3 vòng auto-fix** cho mỗi PR khi CI fail hoặc `[CHANGES_REQUESTED]`. Quá 3 vòng phải dừng và báo lỗi chi tiết cho chủ sở hữu.
- **Format Bot Review (5 mục ngắn):** `Verdict` (`[LGTM]` / `[CHANGES_REQUESTED]`), `Coverage & What changed`, `Verification & Behavior impact`, `Action items` (`[Severity]` `file:line` + cách sửa), `Merge danger` (Two-Way vs One-Way Door).
- **Cổng Merge:** Chỉ hợp lệ khi đủ 3 điều kiện (CI 100% xanh + `[LGTM]` + 0 unresolved threads). Mặc định báo link PR chờ duyệt; chỉ auto `gh pr merge <n> --squash --delete-branch` cho repo được cấp quyền trong `MEMORY.md`, sau đó ghi 1 dòng vào `memory/journal/YYYY-MM.md`.

## 3. Tối Ưu Quota AI

- **Self-Contained Worker:** Worker tự làm chủ vòng đời task (code → verify → push → chỉ báo khi xong hoặc bị chặn).
- **Ephemeral Runs (`--chat new`):** Automation chạy nền phải tách khỏi chat chính.
- **Lightweight Inspection:** Cấm `orca terminal read --screen`; dùng `gh pr view --json`, `gh pr checks`, hoặc `orca terminal read --limit 5`.
- **Context Hygiene:** Đề xuất `/compact` hoặc `orca bot new-chat` sau mỗi milestone lớn.

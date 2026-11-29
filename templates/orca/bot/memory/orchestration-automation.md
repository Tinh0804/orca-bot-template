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
   - Làm rõ thiết kế (`brainstorming`) → lập kế hoạch & chia ticket (`writing-plans` + `backlog-md` nếu repo dùng `backlog/`) → giao từng task gọn sang Worker terminal (`orca-cli` / `orchestration`, fresh context) → review độc lập → `watch-pr`.

## 2. Quy Trình PR & Giới Hạn Vòng Lặp

- **Kiểm tra tài khoản `gh`:** Chạy `git remote -v` + `gh auth status` trước khi tạo/xem/merge PR nếu máy đăng nhập nhiều tài khoản GitHub.
- **Theo dõi theo sự kiện:** Gắn `orca automations watch-pr <owner/repo#n> --bot <bot-name> --prompt "..."`; cấm tạo cron polling.
- **Circuit Breaker:** Tối đa **3 vòng auto-fix** cho mỗi PR khi CI fail hoặc `[CHANGES_REQUESTED]`. Quá 3 vòng phải dừng và báo lỗi chi tiết cho chủ sở hữu.
- **Format Bot Review (5 mục ngắn):** `Verdict` (`[LGTM]` / `[CHANGES_REQUESTED]`), `What changed`, `Verification`, `Action items` (`file:line` + cách sửa), `Merge danger` (Two-Way vs One-Way Door).
- **Cổng Merge:** Chỉ hợp lệ khi đủ 3 điều kiện (CI 100% xanh + `[LGTM]` + 0 unresolved threads). Mặc định báo link PR chờ duyệt; chỉ auto `gh pr merge <n> --squash --delete-branch` cho repo được cấp quyền trong `MEMORY.md`, sau đó ghi 1 dòng vào `memory/journal/YYYY-MM.md`.

## 3. Tối Ưu Quota AI

- **Self-Contained Worker:** Worker tự làm chủ vòng đời task (code → verify → push → chỉ báo khi xong hoặc bị chặn).
- **Ephemeral Runs (`--chat new`):** Automation chạy nền phải tách khỏi chat chính.
- **Lightweight Inspection:** Cấm `orca terminal read --screen`; dùng `gh pr view --json`, `gh pr checks`, hoặc `orca terminal read --limit 5`.
- **Context Hygiene:** Đề xuất `/compact` hoặc `orca bot new-chat` sau mỗi milestone lớn.

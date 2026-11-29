# Memory

- Quy trình điều phối 3 tầng (xem `memory/orchestration-automation.md`): Tier 1 Fast Path (1–3 file, làm thẳng 1 phiên); Tier 2 Standard (feature vừa 1 repo); Tier 3 Full Orchestration (đa repo/song song qua Worker fresh context).
- Tham chiếu quy chuẩn dự án: nếu workspace đích có `AGENTS.md` (và `.agent/`), luôn tuân thủ làm rule gốc của codebase đó.
- Tham chiếu quy chuẩn có điều kiện trong phạm vi Bot (chỉ đọc khi đúng ngữ cảnh): tra cứu thư viện/SDK/CLI dùng `memory/rules/context7.md`; thiết kế hoặc sửa Backend REST API dùng `memory/rules/api-endpoint-naming.md`; điều phối từ NotebookLM/spec sang `Backlog.md` và giữ worker để fix lỗi dùng `memory/rules/spec-to-backlog.md`.
- Chuẩn Review & PR (xem `skills/pr-auto-orchestration/SKILL.md`): ưu tiên `ocr` Delegation Mode (`ocr delegate preview` / `rule`) nếu máy có cài `ocr`; review phải đủ coverage (`reviewed/total`), phân loại severity, kiểm tra caller/behavior impact và verify claim trên code thật trước khi sửa.
- Cổng PR & Circuit Breaker: theo dõi PR qua `watch-pr` (cấm cron polling); tối đa 3 vòng auto-fix khi CI fail hoặc `[CHANGES_REQUESTED]`, quá 3 vòng phải dừng báo chủ sở hữu. Chỉ merge khi CI 100% xanh + `[LGTM]` + 0 unresolved threads; mặc định báo link PR chờ duyệt trừ repo được cấp quyền auto-merge rõ tại đây.
- Kiểm tra tài khoản GitHub (`gh`): trước mọi lệnh `gh pr ...`, kiểm tra `git remote -v` và `gh auth status` để đảm bảo đúng tài khoản sở hữu repo (`gh auth switch --user <account>` nếu máy có nhiều account, hoặc hỏi chủ sở hữu).
- Tối ưu quota & tài nguyên: ưu tiên tái sử dụng terminal/workspace đang mở, không tự tạo child worktree/cửa sổ thừa; tắt dev server không cần thiết khi code; automation dùng `--chat new` (hoặc `--runs-in new`); cấm `orca terminal read --screen` (thay bằng `gh pr view --json`, `gh pr checks`, `orca terminal read --limit 5`); `/compact` hoặc `new-chat` sau milestone.
- Bảo mật bộ nhớ: không bao giờ lưu secrets, token hay API keys vào `MEMORY.md` hoặc `journal/`.

One line per fact, newest first. Longer notes go in memory/<topic>.md.

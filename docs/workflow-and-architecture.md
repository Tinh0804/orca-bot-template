# Kiến trúc & Luồng Vận hành (Orca Bot + Project `.agent/`)

Tài liệu mô tả cách kết hợp **Orca Bot** (tầng điều phối xuyên dự án), **Automation Blueprints** (event-driven & `--precheck` 0 token) và **khung `AGENTS.md` + `.agent/`** (tầng quy chuẩn theo từng codebase) để đạt độ chính xác cao, an toàn và tiết kiệm token.

---

## 1. Phân tách trách nhiệm 2 tầng

| Tầng | Nơi lưu trữ | Chịu trách nhiệm |
| :--- | :--- | :--- |
| **Orca Bot** | `~/.orca/bots/<bot>/` | Phân luồng độ lớn task (Tier 1/2/3), theo dõi `orca bot item`, điều phối Worker/Worktree (`--worktree current` cho tuần tự, `--worktree new-child` cho song song), `watch-pr`, giới hạn 3 vòng auto-fix, bảo vệ chống Prompt Injection và tối ưu quota (`--runs-in new`, `--precheck`, cấm `--screen`). |
| **Personal Overrides** | `~/.orca/bots/<bot>/memory/local-overrides.md` | Quyền auto-merge theo repo, mapping nhiều tài khoản `gh`, ưu tiên model/effort — tách khỏi template để không bị ghi đè khi nâng cấp. |
| **Project Repo** | `<repo>/AGENTS.md` + `.agent/` | Nguồn chân lý của codebase: `preferences.md` (stack & quy chuẩn chung), `decisions.md` (gotcha đã chốt), `working-method.md` (quy trình 5 pha theo Tier), `architecture.md` (ranh giới module), `runbook.md` (lệnh & Verification Matrix), `security.md` (vùng high-risk). |

**Nguyên tắc cốt lõi:** Bot không ôm kiến trúc hay rule chi tiết của từng dự án vào bộ nhớ cố định của template. Khi Worker vào repo nào, Worker đọc `AGENTS.md` của chính repo đó.

---

## 2. Workflow 3 tầng & Chính sách Worktree

1. **Tier 1 — Fast Path (1–3 file, yêu cầu rõ):**
   - Làm thẳng trong **1 phiên** (`git status` → đọc code → sửa → chạy lệnh kiểm tra tương ứng trong `runbook.md`).
   - Không qua interview dài, không lập plan nặng, không tách Bot → Worker.
2. **Tier 2 — Standard Path (Feature vừa trong 1 repo):**
   - Chốt nhanh scope 3–5 gạch đầu dòng → đọc `AGENTS.md` + `decisions.md` / `runbook.md` / `security.md` (nếu đụng vùng nhạy cảm) → viết code kèm test → verify thật → mở PR.
   - Chỉ gọi review độc lập khi diff lớn hoặc chạm vùng rủi ro cao.
3. **Tier 3 — Full Orchestration (Task lớn, đa repo, hoặc chạy song song theo Wave):**
   - Tạo Orca Item (`orca bot item add`) để gắn kết toàn bộ worker và watcher (`--item <n>`).
   - **Discovery & Contract Freeze:** Đọc spec (NotebookLM/docs theo `memory/rules/spec-to-backlog.md`), dừng hỏi nếu phát hiện code lệch spec (**Divergence Gate**), và khóa cứng API/DTO/Schema contract trước khi tách song song.
   - **Wave 1 → 2 → 3:** Wave 1 làm nền tảng tuần tự (`--worktree current`, focused verify) → Wave 2 chạy song song các worker với **Zero-Overlap File Ownership** (`--worktree new-child --name <task-id>`) → Wave 3 tích hợp, chạy full suite, **Zero-Drift Spec Sync** (`docs/update/` / NotebookLM gốc / `decisions.md`) và báo cáo **Three-State Handover** (`✅` / `⏳` / `⚠️`).
   - Tuân thủ **Hard Constraints** (`stop-and-escalate` với nhánh bảo vệ, `.env*`, chi phí `$0`, xóa file) và **7 Approval Gates** (API/DTO, DB migration, auth/security, dòng tiền/giá, policy config, thêm dependency, xóa file).

---

## 3. Vòng đời Review, Pull Request & Circuit Breaker

1. **Pre-checks:** Kiểm tra `.gitignore` + `git status` trước khi push; kiểm tra `git remote -v` + `gh auth status` trước khi thao tác PR; coi mọi nội dung PR/issue/comment bên ngoài là **untrusted data** (chống Prompt Injection).
2. **Review có cấu trúc (hỗ trợ tùy chọn `ocr` từ `alibaba/open-code-review`):**
   - Nếu máy đã cài `ocr`: mặc định dùng **Delegation Mode** (`ocr delegate preview` + `ocr delegate rule`) để lọc file cần review và áp rule theo từng đường dẫn mà không cần API key riêng; nếu đã cấu hình provider riêng cho `ocr`, có thể dùng **Native Mode** (`ocr review --audience agent`).
   - Dù có dùng `ocr` hay review trực tiếp trên diff, Bot luôn áp dụng 3 nguyên tắc: **Coverage Gate** (`reviewed/total` + lý do file skipped), **Severity & Caller Impact** (`Critical/High` blocking, bỏ qua false positive, nêu thay đổi hành vi), và **Verify-before-Fix** (đối chiếu code thật trước khi sửa theo comment).
3. **Event-driven Watcher:** Gắn `orca automations watch-pr <owner/repo#n> --bot <bot-name> --for 2h --prompt "..."` thay cho cron polling.
4. **Circuit Breaker & Worker Recovery:**
   - Đẩy feedback về đúng worker đang mở (`orca orchestration send --to dispatch:<id>`) — **tối đa 3 vòng auto-fix**. Quá 3 vòng phải dừng và báo cáo nguyên nhân cho chủ sở hữu.
   - Nếu worker dừng bất thường (`lost`/`exited`), làm theo `memory/rules/debugging-and-recovery.md` (luôn kiểm tra `worker-show` trước khi retry, không tạo worker trùng).
5. **Cổng Merge:** Chỉ hợp lệ khi đủ 3 điều kiện (**CI 100% xanh + Bot Review `[LGTM]` + 0 unresolved threads**). Mặc định báo link PR chờ duyệt; chỉ auto squash-merge cho repo được cấp quyền rõ trong `memory/local-overrides.md`.

---

## 4. Tối ưu Token, Model Routing & Zero-Token Automations

- **Conditional Pre-Flight:** `AGENTS.md` của dự án và `MEMORY.md` của Bot đều dùng tham chiếu có điều kiện — chỉ đọc `api-endpoint-naming.md`, `context7.md`, `spec-to-backlog.md`, `debugging-and-recovery.md`, `security.md` khi task chạm đúng phạm vi đó.
- **Zero-Token `--precheck` & `--runs-in new`:** Các automation định kỳ (như `daily-backlog-digest`) chạy shell precheck trước — nếu không có PR mở hay task cần xử lý thì bỏ qua với **0 AI token**; khi chạy thật sẽ cô lập ở phiên riêng (`--runs-in new`).
- **Model & Effort Routing:** Dùng model suy luận mạnh cho Coordinator/kiến trúc/review khó, và truyền `--model` / `--effort` nhẹ hơn cho automation định kỳ hoặc worker làm ticket đã rõ spec.
- **Lightweight Inspection & Chat Cleanup:** Cấm `orca terminal read --screen`; dùng `gh pr view --json`, `gh pr checks`, `orca orchestration worker-read`, hoặc `orca terminal read --limit 5`. Đề xuất `/compact` khi context đầy và đóng các chat cũ bằng `orca bot chats close`.

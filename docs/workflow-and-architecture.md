# Kiến trúc & Luồng Vận hành (Orca Bot + Project `.agent/`)

Tài liệu mô tả cách kết hợp **Orca Bot** (tầng điều phối xuyên dự án) với **khung `AGENTS.md` + `.agent/`** (tầng quy chuẩn theo từng codebase) để đạt độ chính xác cao nhưng vẫn tiết kiệm token.

---

## 1. Phân tách trách nhiệm 2 tầng

| Tầng | Nơi lưu trữ | Chịu trách nhiệm |
| :--- | :--- | :--- |
| **Orca Bot** | `~/.orca/bots/<bot>/` | Phân luồng độ lớn task (Tier 1/2/3), điều phối Worker/Worktree (`orca-cli`, `orchestration`), gắn `watch-pr`, giới hạn 3 vòng auto-fix, tối ưu quota (`--chat new`, cấm `--screen`). |
| **Project Repo** | `<repo>/AGENTS.md` + `.agent/` | Nguồn chân lý của codebase: `preferences.md` (stack & quy chuẩn chung), `decisions.md` (gotcha đã chốt), `working-method.md` (quy trình 5 pha theo Tier), `architecture.md` (ranh giới module/layer), `runbook.md` (lệnh & Verification Matrix), `security.md` (vùng high-risk). |

**Nguyên tắc cốt lõi:** Bot không ôm kiến trúc hay rule chi tiết của từng dự án vào bộ nhớ của Bot. Khi Worker vào repo nào, Worker đọc `AGENTS.md` của chính repo đó.

---

## 2. Workflow 3 tầng của Orca Bot

1. **Tier 1 — Fast Path (1–3 file, yêu cầu rõ):**
   - Làm thẳng trong **1 phiên** (check `git status` → đọc code → sửa → chạy lệnh kiểm tra tương ứng trong `runbook.md`).
   - Không qua interview dài, không lập plan nặng, không tách Bot → Worker.
2. **Tier 2 — Standard Path (Feature vừa trong 1 repo):**
   - Chốt nhanh scope 3–5 gạch đầu dòng → đọc `AGENTS.md` + `decisions.md` / `runbook.md` / `security.md` (nếu đụng vùng nhạy cảm) → viết code kèm test → verify thật → mở PR.
   - Chỉ gọi review độc lập khi diff lớn hoặc chạm vùng rủi ro cao.
3. **Tier 3 — Full Orchestration (Task lớn, đa repo, hoặc chạy song song):**
   - Làm rõ yêu cầu (`brainstorming`) → chia kế hoạch/ticket (`writing-plans`, `backlog-md` hoặc mẫu [task-spec-template.md](../templates/spec-ticket/task-spec-template.md)) → giao từng task gọn sang Worker trong ngữ cảnh sạch (fresh context) → review độc lập → theo dõi PR bằng `watch-pr`.

---

## 3. Vòng đời Review, Pull Request & Circuit Breaker

1. Kiểm tra `git remote -v` và `gh auth status` để khớp đúng tài khoản GitHub trước khi thao tác PR.
2. **Review có cấu trúc (hỗ trợ tùy chọn `ocr` từ `alibaba/open-code-review`):**
   - Nếu máy đã cài `ocr`: mặc định dùng **Delegation Mode** (`ocr delegate preview` + `ocr delegate rule`) để lọc file cần review và áp rule theo từng đường dẫn mà không cần API key riêng; nếu đã cấu hình provider riêng cho `ocr`, có thể dùng **Native Mode** (`ocr review --audience agent`).
   - Dù có dùng `ocr` hay review trực tiếp trên diff, Bot vẫn áp dụng 3 nguyên tắc: **Coverage Gate** (liệt kê `reviewed/total` + lý do file skipped), **Severity & Caller Impact** (`Critical/High` blocking, bỏ qua false positive, nêu thay đổi hành vi), và **Verify-before-Fix** (đối chiếu code thật trước khi sửa theo comment).
3. Gắn `orca automations watch-pr <owner/repo#n> --bot <bot-name> --prompt "..."` thay cho cron polling.
4. Nếu CI fail hoặc review có `[CHANGES_REQUESTED]` / thread chưa đóng:
   - Đẩy feedback về đúng worker terminal đang mở (không tạo duplicate worker).
   - **Tối đa 3 vòng auto-fix.** Quá 3 vòng mà chưa pass thì dừng và báo cáo nguyên nhân cho chủ sở hữu.
5. **Cổng Merge:** chỉ hợp lệ khi đủ 3 điều kiện (**CI 100% xanh + Bot Review `[LGTM]` + 0 unresolved threads**). Mặc định báo link PR chờ duyệt; chỉ auto squash-merge cho repo được cấp quyền rõ trong `MEMORY.md`.

---

## 4. Tối ưu Token & Quota

- **Conditional Pre-Flight:** `AGENTS.md` của dự án và `MEMORY.md` của Bot đều dùng tham chiếu có điều kiện — chỉ đọc `api-endpoint-naming.md`, `context7.md`, `spec-to-backlog.md`, `security.md` hay docs liên quan khi task chạm đúng phạm vi đó.
- **Self-Contained Worker:** Worker tự chạy verify và báo khi xong hoặc khi bị chặn; Coordinator không đọc màn hình terminal liên tục.
- **Zero-Overhead Inspection:** Cấm `orca terminal read --screen`; chỉ dùng `gh pr view --json`, `gh pr checks`, hoặc `orca terminal read --limit 5`.
- **Context Hygiene:** Chạy `/compact` khi ngữ cảnh đầy, hoặc mở phiên mới (`orca bot new-chat`) sau mỗi milestone.

# Orca Bot & Project Starter Template

Bộ template gọn nhẹ, tiết kiệm token và an toàn nâng cấp cho **Orca Bot** (điều phối đa tác vụ, `Backlog.md`, vòng đời PR, automation dùng `--precheck` 0 token) kết hợp với **khung quy chuẩn theo từng dự án (`AGENTS.md` + `.agent/`)** — **không đụng cấu hình mặc định của Antigravity (`~/.gemini/`)**.

---

## Kiến trúc 2 tầng

1. **Tầng Orca Bot (`templates/orca/bot/` → `~/.orca/bots/<bot>/`):**
   - **Điều phối 3 tầng + Wave Orchestration:** Tier 1 làm thẳng 1 phiên, Tier 2 chuẩn 1 repo, Tier 3 chạy theo **Wave 1 (Contract Freeze) → Wave 2 (Song song Zero-Overlap File Ownership) → Wave 3 (Tích hợp, Two-Tier Verification, Spec Sync & Three-State Handover)** gắn với `orca bot item` và `Backlog.md`.
   - **Hard Constraints & 7 Approval Gates:** Tách rõ ràng buộc cứng (`stop-and-escalate` cho nhánh bảo vệ, `.env*`, chi phí `$0`, xóa file, Prompt Injection Guard) với rule linh hoạt; tự nhận diện cả `.agent/` lẫn `.agents/` của dự án đích.
   - **Nâng cấp an toàn (Upgrade-safe):** `MEMORY.md` dùng block quản lý tự động (bảo toàn mọi dòng memory có ngày tháng của bạn/Bot), tách riêng `memory/local-overrides.md` không bao giờ bị ghi đè.
   - **Review, Readiness & PR theo sự kiện:** hỗ trợ tùy chọn `ocr` (`open-code-review`) Delegation/Native Mode, kết luận `READY` / `READY WITH WARNINGS` / `BLOCKED`, `orca automations watch-pr`, **Circuit Breaker tối đa 3 vòng auto-fix** và cổng merge an toàn.
   - **Tham chiếu có điều kiện:** `context7.md`, `api-endpoint-naming.md`, `spec-to-backlog.md`, `debugging-and-recovery.md` và mẫu `worker-spec.md` chỉ nạp khi đúng ngữ cảnh.
2. **Tầng Dự án (`templates/project/` → `<repo>/AGENTS.md` + `.agent/`):**
   - Khung sườn **framework-agnostic** lấy `AGENTS.md` làm nguồn chân lý duy nhất, kèm bộ file chung trong `.agent/`: `memory/` (`preferences.md`, `decisions.md`) và `instructions/` (`working-method.md`, `architecture.md`, `runbook.md`, `security.md`).
   - Áp dụng **Conditional Pre-Flight Loading** (đọc theo phạm vi task thay vì đọc toàn bộ docs ở mọi prompt).
3. **Tầng Automation Blueprints (`templates/orca/automations/` + `scripts/setup-automation.sh`):**
   - 3 công thức opt-in dùng `--on`, `--runs-in new` và **`--precheck` (0 token khi không có việc)**: `pr-auto-review`, `ci-failure-triage`, `daily-backlog-digest`.

👉 Xem chi tiết luồng hoạt động tại [docs/workflow-and-architecture.md](docs/workflow-and-architecture.md).

---

## Yêu cầu chuẩn bị

- **Orca App** (đã bật runtime và có `orca` CLI trong `PATH`).
- **GitHub CLI (`gh`)** đã đăng nhập (`gh auth login`) nếu dùng quy trình PR.
- *(Khuyến nghị, cài rời nếu cần)*: `backlog` CLI (`npm install -g backlog.md`) cùng bộ skill `superpowers` và `backlog-md`.
- *(Tùy chọn cho Code Review)*: [alibaba/open-code-review](https://github.com/alibaba/open-code-review) (`ocr` CLI + skill `open-code-review-delegate`):
  ```bash
  npm install -g @alibaba-group/open-code-review
  npx skills add alibaba/open-code-review --skill open-code-review-delegate
  ```
  > Dùng **Delegation Mode** (`ocr delegate`) thì **không cần API key riêng** cho `ocr` (chạy trực tiếp trên model hiện tại của Orca Bot/Antigravity). Nếu muốn dùng **Native Mode** (`ocr review`) với model riêng, cấu hình bằng `ocr config provider`.

---

## Cài đặt nhanh

### 1. Nạp hoặc nâng cấp cấu hình cho Orca Bot
Tạo bot trong Orca trước (hoặc dùng bot mặc định tại `~/.orca/bots/bot/`), sau đó chạy:

```bash
# Xem trước thao tác (không ghi file)
bash scripts/install-bot.sh --bot-dir bot --dry-run

# Cài đặt / nâng cấp an toàn (tự bảo toàn memory cá nhân và local-overrides.md)
bash scripts/install-bot.sh --bot-dir bot --backup --with-skills

# (Tùy chọn) Áp dụng cấu hình bot mặc định qua 'orca bot set'
bash scripts/install-bot.sh --bot-dir bot --configure-bot --code-work workers --questions needs-you
```

> **Lưu ý:** Script **không** ghi đè `bot.json`, `AGENTS.md`, `CLAUDE.md` do Orca quản lý, **không** ghi đè `memory/local-overrides.md` hay các dòng memory cá nhân trong `MEMORY.md`, và **không** đụng `~/.gemini/`.

### 2. Kiểm tra sức khỏe & phát hiện lệch phiên bản (Drift Check)
```bash
bash scripts/check-health.sh --bot-dir bot
```

### 3. Khởi tạo khung `AGENTS.md` + `.agent/` cho một dự án mới
```bash
# Xem trước
bash scripts/init-project.sh /path/to/your-project --dry-run

# Khởi tạo (kèm CLAUDE.md trỏ về @AGENTS.md nếu cần)
bash scripts/init-project.sh /path/to/your-project --with-claude-link
```
Sau khi chạy, mở `<your-project>/.agent/` để điền stack, lệnh test/build và ranh giới bảo mật của dự án đó.

### 4. (Tùy chọn) Tạo Automation theo sự kiện / `--precheck`
Xem chi tiết tại [templates/orca/automations/README.md](templates/orca/automations/README.md):
```bash
# Xem trước lệnh tạo automation (không chạy thật)
bash scripts/setup-automation.sh --preset pr-auto-review --bot Bot --repo owner/repo --dry-run
bash scripts/setup-automation.sh --preset daily-backlog-digest --bot Bot --repo owner/repo --workspace /path/to/project --dry-run
```

### 5. Chạy bộ test tự động cho repo template
```bash
bash scripts/test-templates.sh
```

---

## Tùy chỉnh riêng trên máy (sau khi cài)

Mở `~/.orca/bots/<bot>/memory/local-overrides.md` (file này không bao giờ bị `install-bot.sh` ghi đè) để khai báo:
- Danh sách repo được cấp quyền auto squash-merge (`CI 100% xanh + [LGTM] + 0 unresolved threads`).
- Mapping nhiều tài khoản GitHub (`gh auth switch --user <account>`).
- Ưu tiên phân tầng model/effort cho Coordinator, Worker và Automation.
- Ghi chú workspace/dự án thường dùng.

---

## Cấu trúc thư mục

```text
.
├── .github/workflows/ci.yml
├── README.md
├── LICENSE
├── .gitignore
├── docs/
│   └── workflow-and-architecture.md
├── scripts/
│   ├── install-bot.sh
│   ├── init-project.sh
│   ├── setup-automation.sh
│   ├── check-health.sh
│   └── test-templates.sh
└── templates/
    ├── orca/
    │   ├── automations/
    │   │   ├── README.md
    │   │   └── prompts/
    │   │       ├── pr-auto-review.md
    │   │       ├── ci-failure-triage.md
    │   │       └── daily-backlog-digest.md
    │   └── bot/
    │       ├── SOUL.md
    │       ├── MEMORY.md
    │       ├── memory/
    │       │   ├── local-overrides.md
    │       │   ├── orchestration-automation.md
    │       │   ├── rules/
    │       │   │   ├── context7.md
    │       │   │   ├── api-endpoint-naming.md
    │       │   │   ├── spec-to-backlog.md
    │       │   │   └── debugging-and-recovery.md
    │       │   └── templates/
    │       │       └── worker-spec.md
    │       └── skills/
    │           └── pr-auto-orchestration/SKILL.md
    ├── project/
    │   ├── AGENTS.md
    │   └── .agent/
    │       ├── memory/
    │       │   ├── preferences.md
    │       │   └── decisions.md
    │       └── instructions/
    │           ├── working-method.md
    │           ├── architecture.md
    │           ├── runbook.md
    │           └── security.md
    └── spec-ticket/
        ├── task-spec-template.md
        └── sample-task-spec.md
```

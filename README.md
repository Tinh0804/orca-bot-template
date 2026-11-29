# Orca Bot & Project Starter Template

Bộ template gọn nhẹ, tiết kiệm token cho **Orca Bot** (điều phối đa tác vụ & vòng đời PR) kết hợp với **khung quy chuẩn theo từng dự án (`AGENTS.md` + `.agent/`)** — **không đụng cấu hình mặc định của Antigravity (`~/.gemini/`)**.

---

## Kiến trúc 2 tầng

1. **Tầng Orca Bot (`templates/orca/bot/` → `~/.orca/bots/<bot>/`):**
   - Điều phối theo **3 mức độ (Tier 1 / 2 / 3)**: task nhỏ làm thẳng 1 phiên, feature vừa đi quy trình chuẩn, task lớn mới chia Worker độc lập.
   - Theo dõi PR theo sự kiện (`orca automations watch-pr`), **Circuit Breaker tối đa 3 vòng auto-fix**, cổng merge an toàn (`CI xanh + [LGTM] + 0 unresolved threads`).
   - Tham chiếu rule con theo điều kiện (`memory/rules/context7.md`, `memory/rules/api-endpoint-naming.md`) để không đốt token ở các tác vụ không liên quan.
2. **Tầng Dự án (`templates/project/` → `<repo>/AGENTS.md` + `.agent/`):**
   - Khung sườn **framework-agnostic** lấy cảm hứng từ mô hình `AGENTS.md` làm nguồn chân lý duy nhất, kèm bộ file thực chiến sẵn dùng trong `.agent/`: `memory/` (`preferences.md`, `decisions.md`) và `instructions/` (`working-method.md`, `architecture.md`, `runbook.md`, `security.md`).
   - Áp dụng **Conditional Pre-Flight Loading** (đọc theo phạm vi task thay vì đọc toàn bộ docs ở mọi prompt).
   - Bạn tự điền stack, lệnh build/test và kiến trúc riêng của từng dự án sau khi khởi tạo.

👉 Xem chi tiết luồng hoạt động tại [docs/workflow-and-architecture.md](docs/workflow-and-architecture.md).

---

## Yêu cầu chuẩn bị

- **Orca App** (đã bật runtime và có `orca` CLI trong `PATH`).
- **GitHub CLI (`gh`)** đã đăng nhập (`gh auth login`) nếu dùng quy trình PR.
- *(Khuyến nghị, cài rời nếu cần)*: bộ skill `superpowers` và `backlog-md` cho quy trình brainstorming/planning/TDD/review.
- *(Tùy chọn cho Code Review)*: [alibaba/open-code-review](https://github.com/alibaba/open-code-review) (`ocr` CLI + skill `open-code-review-delegate`) để chọn file diff, kiểm tra coverage và map rule theo đường dẫn:
  ```bash
  npm install -g @alibaba-group/open-code-review
  npx skills add alibaba/open-code-review --skill open-code-review-delegate
  ```
  > Dùng **Delegation Mode** (`ocr delegate`) thì **không cần API key riêng** cho `ocr` (chạy trực tiếp trên model hiện tại của Orca Bot/Antigravity). Nếu muốn dùng thêm **Native Mode** (`ocr review`) với model riêng, cấu hình bằng `ocr config provider`. Với từng repo cụ thể, có thể tự tạo thêm `.opencodereview/rule.json` để gắn rule review theo đường dẫn file.

---

## Cài đặt nhanh

### 1. Nạp cấu hình cho Orca Bot
Tạo bot trong Orca trước (hoặc dùng bot mặc định tại `~/.orca/bots/bot/`), sau đó chạy:

```bash
# Xem trước thao tác (không ghi file)
bash scripts/install-bot.sh --bot-dir bot --dry-run

# Cài đặt (có backup bản cũ và cài thêm skill orca-cli, orchestration)
bash scripts/install-bot.sh --bot-dir bot --backup --with-skills
```

> **Lưu ý:** Script **không** ghi đè `bot.json`, `AGENTS.md`, `CLAUDE.md` do Orca quản lý và **không** sửa `~/.gemini/GEMINI.md` hay `settings.json` mặc định.

### 2. Kiểm tra sức khỏe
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

---

## Tùy chỉnh riêng trên máy (sau khi cài)

Mở `~/.orca/bots/<bot>/MEMORY.md` để thêm các rule cá nhân (không cần commit ngược lại template công khai này):

- **Cấp quyền auto-merge cho một repo cụ thể:**
  ```markdown
  - Với repo `<owner>/<repo>`, sau khi CI 100% xanh + Bot Review `[LGTM]` + 0 unresolved threads, cho phép tự động `gh pr merge --squash --delete-branch`.
  ```
- **Ghi chú tài khoản GitHub (nếu máy dùng nhiều account `gh`):**
  ```markdown
  - Dùng `gh auth switch --user <account>` tương ứng theo từng repo trước khi mở/merge PR.
  ```

---

## Cấu trúc thư mục

```text
.
├── README.md
├── LICENSE
├── .gitignore
├── docs/
│   └── workflow-and-architecture.md
├── scripts/
│   ├── install-bot.sh
│   ├── init-project.sh
│   └── check-health.sh
└── templates/
    ├── orca/bot/
    │   ├── SOUL.md
    │   ├── MEMORY.md
    │   ├── memory/
    │   │   ├── orchestration-automation.md
    │   │   └── rules/
    │   │       ├── context7.md
    │   │       ├── api-endpoint-naming.md
    │   │       └── spec-to-backlog.md
    │   └── skills/
    │       └── pr-auto-orchestration/SKILL.md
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

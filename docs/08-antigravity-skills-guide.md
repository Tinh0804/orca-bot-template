# Hướng Dẫn & Bộ Kỹ Năng Đề Xuất (Antigravity Skills Guide)

Tài liệu này tổng hợp chi tiết các bộ kỹ năng (**Skills**) được cấu hình và sử dụng trong môi trường thực tế của **Antigravity (AGY)** và **Orca**, giúp tăng cường sức mạnh lập trình, điều phối đa agent và tự động hóa hệ thống.

---

## 1. Cơ Chế Hoạt Động của Skills trong Antigravity

Mỗi Skill là một thư mục độc lập chứa tệp định nghĩa bắt buộc **`SKILL.md`** kèm phần metadata YAML frontmatter (`name`, `description`):

```text
skills/
└── <tên-skill>/
    ├── SKILL.md          # (Bắt buộc) Khai báo tên, mô tả và hướng dẫn chi tiết
    ├── scripts/          # (Tùy chọn) Script tiện ích hỗ trợ thực thi
    ├── examples/         # (Tùy chọn) Ví dụ tham khảo
    └── references/       # (Tùy chọn) Tài liệu bổ trợ chuyên sâu
```

### Nguyên tắc Tiết kiệm Token (Progressive Disclosure):
- **Giai đoạn khởi động:** AGY chỉ nạp phần `name` và `description` của skill vào context hệ thống (tiêu tốn rất ít token).
- **Giai đoạn thực thi:** Chỉ khi yêu cầu của người dùng khớp với mô tả của skill (hoặc khi người dùng yêu cầu kích hoạt trực tiếp), AGY mới nạp toàn bộ nội dung hướng dẫn `SKILL.md` để thực hiện.

---

## 2. Vị Trí Cài Đặt (Installation Paths)

1. **Cài đặt Toàn cục (Global Scope - Khuyến nghị):**
   - Áp dụng cho mọi workspace và phiên làm việc trên máy tính:
     - Linux / macOS: `~/.gemini/config/skills/`
     - Windows: `%USERPROFILE%\.gemini\config\skills\`
2. **Cài đặt Theo Dự án (Workspace Scope):**
   - Áp dụng riêng cho repository cụ thể: `<project-root>/.agents/skills/` hoặc `<project-root>/.gemini/skills/`.

---

## 3. Danh Sách Kỹ Năng Đề Xuất (Kèm Link GitHub Trực Tiếp)

Dưới đây là các bộ kỹ năng tiêu biểu được cấu hình sẵn trong hệ thống:

```
~/.gemini/config/skills/
├── orca-cli ↗                     # Điều khiển Orca CLI (Worktrees, Terminals, Browser)
├── orca-computer-use ↗            # Tự động hóa giao diện nền (GUI Computer Use)
├── orchestration ↗                # Điều phối đa agent worker của Orca
├── project-task-rules             # Quy tắc can thiệp code an toàn (skills-antigravity)
├── supermemory-login ↗            # Đăng nhập hệ thống bộ nhớ Supermemory
├── supermemory-logout ↗           # Đăng xuất Supermemory
└── supermemory-status ↗           # Kiểm tra trạng thái kết nối Supermemory
```

---

### Nhóm 1: Bộ Kỹ Năng Cốt Lõi Antigravity ([skills-antigravity](https://github.com/manhhuy140805/skills-antigravity))

Bộ kỹ năng chuẩn mực được phát triển và tối ưu cho AGY:  
🔗 **Kho mã nguồn:** [https://github.com/manhhuy140805/skills-antigravity](https://github.com/manhhuy140805/skills-antigravity)

| Kỹ Năng (Skill) | Liên kết GitHub | Mô Tả & Ứng Dụng Thực Chiến |
| :--- | :--- | :--- |
| **`project-task-rules`** | [Xem trên GitHub ↗](https://github.com/manhhuy140805/skills-antigravity/tree/main/project-task-rules) | **Quy chuẩn sửa code an toàn:** Bắt buộc kiểm tra mã nguồn trước/sau chỉnh sửa, giới hạn phạm vi can thiệp tối thiểu (minimal scope), chống sửa lan man ngoài spec và xuất báo cáo hoàn tất chuẩn. |
| **`agent-workflow`** | [Xem trên GitHub ↗](https://github.com/manhhuy140805/skills-antigravity/tree/main/agent-workflow) | **Quy trình chuẩn 7 giai đoạn:** Tự động điều phối toàn diện: Task Ingestion $\rightarrow$ Grilling $\rightarrow$ Git Branching $\rightarrow$ TDD Implementation $\rightarrow$ Quality Gates $\rightarrow$ Progress Sync $\rightarrow$ PR Review Loop. |
| **`git-convention`** | [Xem trên GitHub ↗](https://github.com/manhhuy140805/skills-antigravity/tree/main/git-convention) | **Quy ước Git chuyên nghiệp:** Bắt buộc tuân thủ Conventional Commits, quy tắc đặt tên branch (`feat/...`, `fix/...`), cấu trúc PR description và quy chuẩn squash-merge. |
| **`frontend-backend-integration`** | [Xem trên GitHub ↗](https://github.com/manhhuy140805/skills-antigravity/tree/main/frontend-backend-integration) | **Tích hợp API Frontend - Backend an toàn:** Tiêu thụ API contract chuẩn (Auth, Profiles, CRUD, File Upload, Pagination), coi Backend là nguồn sự thật (Read-only source of truth). |
| **`worktree-setup`** | [Xem trên GitHub ↗](https://github.com/manhhuy140805/skills-antigravity/tree/main/worktree-setup) | **Quản lý Git Worktree cô lập:** Khởi tạo workspace độc lập trong `.worktrees/` để thực hiện nhiều task cùng lúc mà không ảnh hưởng nhánh hiện tại. |
| **`general-analysis-report`** | [Xem trên GitHub ↗](https://github.com/manhhuy140805/skills-antigravity/tree/main/general-analysis-report) | **Báo cáo kỹ thuật đa chiều:** Phân tích mã nguồn chuyên sâu, đánh giá rủi ro kiến trúc, tổng hợp đa góc nhìn với các mức độ kiểm chứng rõ ràng. |
| **`workspace-and-git-rules`** | [Xem trên GitHub ↗](https://github.com/manhhuy140805/skills-antigravity/tree/main/workspace-and-git-rules) | **Bảo mật mã nguồn & Secrets:** Bảo vệ an toàn các tệp nhạy cảm (`.env`, private keys), ngăn chặn rò rỉ credential và giữ vững ranh giới an toàn của workspace. |
| **`feature-task-discovery`** | [Xem trên GitHub ↗](https://github.com/manhhuy140805/skills-antigravity/tree/main/feature-task-discovery) | **Phân tích backlog & Đề xuất task:** Tự động phân tích codebase frontend/backend để tìm tính năng còn thiếu và lập đề xuất task backlog. |

---

### Nhóm 2: Kỹ Năng Nền Tảng Orca Platform ([Orca Built-in Skills](https://orca.run))

Các kỹ năng do Orca Platform cung cấp sẵn (thường nằm tại `~/.agents/skills/` và được tạo symlink sang thư mục skills của AGY):

| Kỹ Năng (Skill) | Mục Đích & Khả Năng |
| :--- | :--- |
| **`orca-cli`** | **Điều khiển Orca qua Dòng lệnh:** Thao tác trực tiếp với worktrees, terminals, repos, automations, comments và Orca Embedded Browser thông qua lệnh `orca`. Cho phép chụp ảnh màn hình trang web, đọc và gửi input vào terminal worker. |
| **`orca-computer-use`** | **Tự Động Hóa Giao Diện Nền (GUI Computer Use):** Điều khiển giao diện cửa sổ ứng dụng (Chrome, Edge, desktop app) ở chế độ chạy nền mà không chiếm bàn phím/chuột của người dùng (accessibility tree, click, gõ phím, chụp ảnh màn hình). |
| **`orchestration`** | **Điều Phối Đa Agent Cấp Cao:** Khởi chạy và phân công công việc sang các worker agent độc lập (Orca workers), quản lý đồ thị tác vụ (Task DAGs), cơ chế hỏi-đáp (ask/reply) và decision gates. |

---

### Nhóm 3: Kỹ Năng Bộ Nhớ Dài Hạn Supermemory ([antigravity-supermemory](https://github.com/supermemoryai/antigravity-supermemory))

Bộ kỹ năng tích hợp với hệ thống bộ nhớ đám mây Supermemory:  
🔗 **Kho mã nguồn:** [https://github.com/supermemoryai/antigravity-supermemory](https://github.com/supermemoryai/antigravity-supermemory)

| Kỹ Năng (Skill) | Liên kết GitHub | Mục Đích |
| :--- | :--- | :--- |
| **`supermemory-login`** | [Xem trên GitHub ↗](https://github.com/supermemoryai/antigravity-supermemory/tree/main/skills/supermemory-login) | Xác thực và đăng nhập tài khoản Supermemory cho Agent. |
| **`supermemory-logout`** | [Xem trên GitHub ↗](https://github.com/supermemoryai/antigravity-supermemory/tree/main/skills/supermemory-logout) | Đăng xuất và xóa phiên làm việc với Supermemory. |
| **`supermemory-status`** | [Xem trên GitHub ↗](https://github.com/supermemoryai/antigravity-supermemory/tree/main/skills/supermemory-status) | Kiểm tra trạng thái kết nối, tài khoản đăng nhập và không gian bộ nhớ (Memory Space) của dự án. |

---

### Nhóm 4: Kỹ Năng Tự Động Hóa PR của Bot Zip (`pr-auto-orchestration`)
- **Vị trí trong repo:** [`templates/orca/bot/skills/pr-auto-orchestration/SKILL.md`](../templates/orca/bot/skills/pr-auto-orchestration/SKILL.md)
- **Mục đích:** Kỹ năng độc quyền của Orca Bot Zip để tự động gắn `watch-pr`, theo dõi CI failure, giám sát kết quả Bot Review và tự động squash-merge vào nhánh chính khi đạt chuẩn.

---

## 4. Hướng Dẫn Cài Đặt & Tạo Cấu Trúc Symlink (Như Ảnh Mẫu)

Để thiết lập đúng cấu trúc thư mục như trong ảnh minh họa (gồm cả skill clone và symlink):

```bash
# 1. Tạo thư mục skills nếu chưa có
mkdir -p ~/.gemini/config/skills
cd ~/.gemini/config/skills

# 2. Clone bộ kỹ năng Antigravity
git clone https://github.com/manhhuy140805/skills-antigravity.git /tmp/skills-antigravity
cp -r /tmp/skills-antigravity/* ~/.gemini/config/skills/
rm -rf /tmp/skills-antigravity

# 3. Tạo symlinks cho các kỹ năng Orca Platform (từ ~/.agents/skills)
ln -sf ~/.agents/skills/orca-cli ~/.gemini/config/skills/orca-cli
ln -sf ~/.agents/skills/orca-computer-use ~/.gemini/config/skills/orca-computer-use
ln -sf ~/.agents/skills/orchestration ~/.gemini/config/skills/orchestration

# 4. Clone và tạo symlinks cho Supermemory Skills (nếu có sử dụng)
if [ -d "$HOME/.gemini/config/plugins/supermemory/skills" ]; then
  ln -sf ~/.gemini/config/plugins/supermemory/skills/supermemory-login ~/.gemini/config/skills/supermemory-login
  ln -sf ~/.gemini/config/plugins/supermemory/skills/supermemory-logout ~/.gemini/config/skills/supermemory-logout
  ln -sf ~/.gemini/config/plugins/supermemory/skills/supermemory-status ~/.gemini/config/skills/supermemory-status
fi

# 5. Kiểm tra danh sách kỹ năng
ls -la ~/.gemini/config/skills
```
Sau khi cài đặt, AGY sẽ tự động phát hiện và sử dụng các kỹ năng này trong mọi phiên làm việc tiếp theo.

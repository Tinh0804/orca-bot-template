# Phân tích Chuyên sâu Antigravity (AGY CLI & Engine)

Tài liệu này cung cấp cái nhìn chi tiết và chuyên sâu nhất về cách thức hoạt động, tùy biến cấu hình và mở rộng khả năng của **Antigravity (AGY)**.

---

## 1. Cấu trúc Cấu hình `~/.gemini/`

Khi AGY khởi chạy, engine đọc các file cấu hình theo phân cấp:
```
~/.gemini/
├── GEMINI.md                          # Bộ quy tắc định hướng hành vi (Rules)
├── antigravity-cli/
│   ├── settings.json                  # Cấu hình runtime, model, permissions
│   └── statusline.sh                  # Custom dynamic powerline script
└── config/
    ├── hooks.json                     # Lifecycle hook triggers
    ├── mcp_config.json                # Model Context Protocol servers
    └── scripts/                       # Custom hook scripts (memory-guard, v.v.)
```

---

## 2. Giải mã File `settings.json`

File `settings.json` định nghĩa các thông số then chốt điều khiển Agent:

```json
{
  "agentMode": "accept-edits",
  "allowNonWorkspaceAccess": true,
  "artifactReviewPolicy": "always-proceed",
  "colorScheme": "dark",
  "enableTerminalSandbox": true,
  "model": "Gemini 3.8 Flash (High)",
  "permissions": {
    "allow": [
      "command(npm run typecheck)",
      "command(npm run lint)",
      "command(npm run test)",
      "command(git status)",
      "command(git diff)",
      "command(docker compose)"
    ]
  }
}
```

### Ý nghĩa các trường:
- **`agentMode: "accept-edits"`**: Tự động chấp nhận các chỉnh sửa file do Agent đề xuất mà không yêu cầu người dùng xác nhận thủ công từng diff nhỏ, tăng tốc độ lập trình tự động.
- **`allowNonWorkspaceAccess: true`**: Cho phép agent đọc/ghi vào các file cấu hình ngoài workspace (như `~/.gemini/`, `~/.orca/`) khi cần thiết.
- **`artifactReviewPolicy: "always-proceed"`**: Cho phép agent tự động thực thi các kế hoạch (plans) mà không dừng lại chờ nút "Proceed".
- **`model: "Gemini 3.8 Flash (High)"`**: Sử dụng phiên bản Flash tối ưu tốc độ và chi phí nhưng vẫn đảm bảo khả năng lập trình logic cao cấp.
- **`permissions.allow`**: Danh sách whitelist các lệnh shell được phép chạy tự động mà không hiển thị prompt xin quyền, giúp worker chạy liền mạch trong terminal mà không bị treo chờ input.

---

## 3. Statusline Tùy biến (`statusline.sh`)

Script `statusline.sh` được kích hoạt mỗi khi terminal render một turn mới. Script này nhận vào một chuỗi JSON qua `stdin` chứa ngữ cảnh của AGY và xuất ra thanh trạng thái dạng Powerline có màu sắc sinh động:

### Dữ liệu nhận từ Stdin (JSON Payload):
- `.workspace.current_dir`: Đường dẫn thư mục hiện tại.
- `.vcs.branch`: Nhánh Git hiện tại (fallback sang `git branch --show-current`).
- `.vcs.dirty`: Trạng thái sạch/bẩn của Git tree.
- `.context_window.used_percentage`: Phần trăm cửa sổ ngữ cảnh đã sử dụng (0 - 100%).
- `.terminal_width`: Chiều rộng hiện tại của màn hình terminal.

### Logic hiển thị:
1. **Workspace:** Chỉ lấy 2 cấp thư mục cuối (ví dụ `vidzflow/backend` hoặc `score-up/score-up-toeic-fe`) để tiết kiệm không gian.
2. **Git Status:** Phân tích chi tiết bằng `git status --porcelain`:
   - `+A`: Số lượng file mới thêm vào.
   - `~M`: Số lượng file bị chỉnh sửa/rename.
   - `-D`: Số lượng file bị xóa.
   - Nếu tree sạch sẽ hiển thị `✓` xanh.
3. **Context Gauge:**
   - Dưới 70%: Màu xanh lá (An toàn).
   - 70% - 89%: Màu vàng (Cảnh báo).
   - 90% trở lên: Màu đỏ (Khuyến nghị chạy `/compact` ngay lập tức).
4. **Căn lề tự động (Gap padding):** Đo chính xác số ký tự hiển thị để đẩy khối Context sang sát mép phải của terminal, giữ cho giao diện luôn cân đối và chuyên nghiệp.

---

## 4. Vòng đời Sự kiện & Hooks (`hooks.json`)

Hooks cho phép can thiệp vào các thời điểm quan trọng của vòng lặp Agent:

| Hook Event | Thời điểm kích hoạt | Ứng dụng thực tế |
| :--- | :--- | :--- |
| **`PreInvocation`** | Trước khi Agent xử lý prompt mới | Inject bộ nhớ, kiểm tra token quota, báo hiệu Orca |
| **`PostInvocation`** | Sau khi Agent hoàn tất lượt trả lời | Đồng bộ log, cập nhật trạng thái terminal |
| **`PreToolUse`** | Trước khi một công cụ (Tool) được gọi | Kiểm tra quyền hạn, chặn lệnh nguy hiểm |
| **`PostToolUse`** | Sau khi công cụ hoàn tất thực thi | Bắt log lỗi, ghi nhận thay đổi file |
| **`Stop`** | Khi Agent kết thúc phiên làm việc | Dọn dẹp tài nguyên nền, ngắt process con |

---

## 5. Tích hợp Máy chủ MCP (`mcp_config.json`)

AGY hỗ trợ chuẩn **Model Context Protocol (MCP)**, cho phép kết nối với các công cụ bên ngoài:

```json
{
  "mcpServers": {
    "claude-mem": {
      "command": "node",
      "args": [
        "/path/to/claude-mem/scripts/mcp-server.cjs"
      ]
    }
  }
}
```
Khi kích hoạt, Agent có khả năng tự động tra cứu ký ức từ các phiên làm việc trước thông qua các công cụ MCP chuyên biệt.

---

## 6. Quy tắc Toàn cục `GEMINI.md`

`GEMINI.md` là kim chỉ nam định hướng tư duy lập trình của AGY:
1. **Context7 First:** Bắt buộc tra cứu tài liệu mới qua `ctx7` trước khi viết code cho các framework lớn (Next.js, NestJS, Tailwind, Prisma).
2. **RESTful API Standards:** Tuân thủ chuẩn danh từ số nhiều (`/study-modules/:id/questions`), không dùng động từ trong URI, hỗ trợ pagination chuẩn (`page`, `limit`).
3. **TDD & Clean Code:** Viết unit test trước, không commit code lỗi, tự động kiểm tra `lint` và `typecheck` trước khi push.

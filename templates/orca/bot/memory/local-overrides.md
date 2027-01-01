# Local Overrides (Personal & Machine-Specific)

> File này dành riêng cho cấu hình cá nhân của bạn trên máy hiện tại.
> `install-bot.sh` chỉ tạo file này lần đầu và **không bao giờ ghi đè** khi bạn cập nhật template.
> Không lưu secrets, API keys hay token tại đây.

---

## 1. Quyền Auto Squash-Merge Theo Repo
Mặc định Bot chỉ báo link PR chờ bạn duyệt. Chỉ liệt kê các repo bạn cho phép tự động `gh pr merge --squash --delete-branch` sau khi đủ cổng (`CI 100% xanh + [LGTM] + 0 unresolved threads`):
- *(Chưa cấp quyền cho repo nào — ví dụ: `- <owner>/<repo>: cho phép auto squash-merge khi pass đầy đủ cổng review & CI.`)*

---

## 2. Nhánh Bảo Vệ & Ngân Sách Tác Vụ Ngoài
- **Protected Branches (cấm push trực tiếp):** `main`, `master`, `production`
- **External Cost Limit (mặc định):** `$0` *(chỉ vượt mức khi chủ sở hữu phê duyệt rõ cho phiên/dự án cụ thể)*

---

## 3. External API / NotebookLM Allowlist (Spec Sync)
Default-deny với mọi API ngoài có xác thực hoặc ghi dữ liệu, trừ các tài nguyên được liệt kê rõ tại đây:
- *(Ví dụ: `- Project <Name> -> NotebookLM ID: <uuid> (operation: spec-sync)`)*

---

## 4. Mapping Tài Khoản GitHub (`gh auth switch`)
Nếu máy đăng nhập nhiều tài khoản `gh`, khai báo repo/org nào đi với tài khoản nào:
- *(Ví dụ: `- Org/User <org-a> -> dùng account <gh-user-a>`)*

---

## 5. Phân Bổ Model / Effort Ưu Tiên (Tuỳ Chọn)
Ghi đè mức mặc định trong `memory/orchestration-automation.md` nếu bạn muốn cố định model theo vai trò:
- **Coordinator / Review / Kiến trúc:** `[Mặc định theo orca bot set]`
- **Worker triển khai ticket rõ spec:** `[Mặc định theo agent hoặc ghi rõ --agent / --model / --effort]`
- **Automation định kỳ / triage nhẹ:** `[Ghi rõ model nhẹ nếu muốn tiết kiệm quota]`

---

## 6. Ghi Chú Workspace / Dự Án Thường Dùng
- *(Thêm đường dẫn repo, nhánh mặc định, hoặc ràng buộc vận hành riêng của từng dự án đang làm tại đây.)*

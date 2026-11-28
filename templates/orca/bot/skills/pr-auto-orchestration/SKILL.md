---
name: pr-auto-orchestration
description: Event-driven GitHub PR review, CI failure handling, watch-pr lifecycle, and auto squash-merge orchestration for Zip across projects.
---

# PR Auto-Orchestration (Event-Driven)

Use this skill whenever orchestrating development tasks that produce GitHub Pull Requests.

## 1. When a worker starts or works on code
- Reuse existing open workspaces/terminals (`orca worktree ps`, `orca terminal list`); do NOT create new child worktrees or extra agent windows unless explicitly requested.
- Structure deliverables as Matt Pocock **Tracer-Bullet Tickets** (`/to-tickets`) declaring explicit **blocking edges** (`Blocked by` / `Blocks`).
- Track every deliverable in an Item (`orca bot item add` / `orca bot item link`).
- Manage project tasks strictly via `Backlog.md` (`npx backlog task/board`); do NOT require updating progress or reports in `docs/TASK_REPORTS.md` or `docs/implementation-plan.md`.
- Enforce Context Hygiene: each worker executes in a fresh context window, runs strict TDD (`/tdd`), performs two-axis self-review (`/code-review`: Standards + Spec), and opens PR following `/pr` guidelines (Before/After evidence + Two-Way Door call).

## 2. When a PR is opened on a connected repo (e.g. `<your-org>/<your-repo>`)
1. Do NOT create polling crons (`* * * * *`) or repeated timer loops for GitHub CI/PR status.
2. Attach a single event wait:
   ```bash
   orca automations watch-pr <owner/repo#n> --bot Zip --prompt "..."
   ```
   and set the Item to `waiting` referencing that `watch-pr`.
3. `Auto-Review PR Mới (VidzFlow)` (`github.pr_opened`) automatically reviews the diff in the PR thread via `orca bot reply`.

## 3. When `watch-pr` or `github.ci_failed` wakes you
1. Inspect PR state, checks, and unresolved threads using `gh pr view` / `gh pr checks` / GraphQL reviewThreads.
2. **CHECK BOT REVIEW COMPLETION FIRST:**
   - Verify that bot review has actually completed and submitted its review (`gh pr view --json reviews`).
   - If CI passed but bot review is still running / not yet submitted: DO NOT MERGE! Wait for bot review to post.
3. **If CI failed, conflict exists, or bot review has findings/requested changes:**
   - Send exact logs/review feedback to the existing open worker terminal (`orca terminal send` or `orca orchestration send`) — never spawn a duplicate worker.
   - Worker either fixes code or provides clear technical refutation, then commits and pushes.
   - Re-attach `watch-pr` ONLY after the worker pushes the fix commit so bot reviews again.
   - Repeat this cycle until review is fully cleared.
4. **If and only if:**
   - Bot review has finished and explicitly posted `[LGTM]`.
   - 0 unresolved review threads.
   - 100% CI checks green (`SUCCESS`).
   -> For `<your-org>/<your-repo>`: automatically run `gh pr merge <n> --squash`, close the Item (`orca bot item done <n>`), append to `memory/journal/YYYY-MM.md`, report in the project chat, and dispatch the next task to the existing terminal.
   -> For other projects without auto-merge authorization: report ready-to-merge với PR URL and await owner confirmation.

## 4. Quota & Context Lifecycle Optimization (Tiết kiệm 80% Token)
1. **Self-contained Worker PR Lifecycle:** Khi giao task cho worker terminal, luôn ghi rõ yêu cầu worker tự làm chủ PR (code -> test -> commit push -> tự theo dõi CI & bot review -> chỉ báo cáo khi hoàn tất). Coordinator không chạy timer loop để đọc terminal liên tục.
2. **Ephemeral Automations (`--chat new`):** Mọi automation kiểm tra định kỳ hoặc watcher nếu không dùng `--on` thì BẮT BUỘC dùng `--chat new` hoặc chạy nền độc lập để không làm phình context phiên chat chính.
3. **Lightweight Status Inspection:**
   - TUYỆT ĐỐI KHÔNG dùng `orca terminal read --screen` (ngốn 3.000–5.000 tokens kèm mã escape ANSI).
   - Chỉ dùng lệnh có cấu trúc nhẹ: `gh pr view <n> --json state,mergeable,title,url` (~50 tokens), `gh pr checks <n>`, hoặc `orca terminal read --limit 5` khi thực sự cần đọc dòng cuối.
4. **Context Compaction & Session Reset:**
   - Sau khi hoàn thành một cụm task/milestone hoặc khi phiên chat tích lũy context lớn, Coordinator chủ động đề xuất `/compact` hoặc khởi động phiên mới qua `orca bot new-chat` để reset context từ 200k tokens về 3k tokens.

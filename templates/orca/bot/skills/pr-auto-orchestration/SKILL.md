---
name: pr-auto-orchestration
description: Event-driven GitHub PR review, CI failure handling, watch-pr lifecycle, and safe squash-merge orchestration across projects.
---

# PR Auto-Orchestration (Event-Driven)

Use this skill whenever orchestrating development tasks that produce GitHub Pull Requests.

## 0. GitHub Account Check
- Before running `gh pr create`, `gh pr view`, `gh pr checks`, or `gh pr merge`, check `git remote -v` and `gh auth status` to ensure the active `gh` account matches the repository owner (`gh auth switch --user <account>` if needed, or ask the owner if uncertain).

## 1. When a worker starts or works on code
- Reuse existing open workspaces/terminals (`orca worktree ps`, `orca terminal list` via `orca-cli`); do NOT create new child worktrees or extra agent windows unless explicitly requested.
- Follow the target repository's `AGENTS.md` / `.agent/` rules first if present, and track tasks in `Backlog.md` (`backlog` CLI / `backlog/`) when the repo uses it.
- Enforce Context Hygiene: for Tier 2/3 tasks, execute in a fresh context window, run real verification commands before claiming completion, perform independent review when warranted, and open PR with verification evidence and risk assessment (Two-Way Door vs One-Way Door).

## 2. When a PR is opened
1. Do NOT create polling crons (`* * * * *`) or repeated timer loops for GitHub CI/PR status.
2. Attach an event wait targeting the active bot (replace `<bot-name>` with your Orca bot name, e.g. `Bot`):
   ```bash
   orca automations watch-pr <owner/repo#n> --bot <bot-name> --prompt "..."
   ```

## 3. When `watch-pr` or a GitHub failure event wakes you
1. Inspect PR state, checks, and unresolved threads using `gh pr view` / `gh pr checks` / GraphQL `reviewThreads`.
2. **CHECK BOT REVIEW COMPLETION FIRST:**
   - Verify that bot review has actually completed and submitted its review (`gh pr view --json reviews`).
   - If CI passed but bot review is still running or not yet submitted: DO NOT MERGE. Wait for bot review to post.
3. **If CI failed, conflict exists, or bot review has findings / `[CHANGES_REQUESTED]`:**
   - Enforce a **maximum of 3 auto-fix rounds** per PR. If unresolved after 3 rounds, stop immediately and report the exact failure logs/threads to the owner.
   - Within the 3-round budget, send exact logs/review feedback to the existing open worker terminal (`orca terminal send` or `orca orchestration send`) — never spawn a duplicate worker.
   - Worker fixes code or provides clear technical refutation, runs real verification checks, then commits and pushes.
   - Re-attach `watch-pr` ONLY after the worker pushes the fix commit so review runs again.
4. **If and only if:**
   - Bot review has finished and explicitly posted `[LGTM]` (or owner-approved review policy for the repo is satisfied).
   - 0 unresolved review threads.
   - 100% CI checks green (`SUCCESS`).
   - Check `MEMORY.md` to see whether the owner explicitly granted auto-merge permission for this repository:
     - **If explicitly authorized in `MEMORY.md`:** run `gh pr merge <n> --squash --delete-branch`, append to `memory/journal/YYYY-MM.md`, report in chat, and dispatch the next unblocked task to the existing terminal.
     - **Default (no explicit auto-merge authorization):** report ready-to-merge with the PR URL, verification summary, and risk note, then await owner confirmation before merging.

## 4. Quota & Context Lifecycle Optimization
1. **Self-contained Worker PR Lifecycle:** Instruct workers to own their PR lifecycle (code -> verify -> commit/push -> report clearly when ready or blocked) so the coordinator does not poll terminals repeatedly.
2. **Ephemeral Automations (`--chat new`):** Isolate periodic checks or watchers into separate chats so the main conversation context stays small.
3. **Lightweight Status Inspection:**
   - NEVER use `orca terminal read --screen` (wastes thousands of tokens on ANSI output).
   - Prefer structured lightweight commands: `gh pr view <n> --json state,mergeable,title,url`, `gh pr checks <n>`, or `orca terminal read --limit 5` only when needed.
4. **Context Compaction & Session Reset:**
   - Propose `/compact` when context grows large, or start a fresh chat after completing a milestone.

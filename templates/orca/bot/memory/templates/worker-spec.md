# [TASK-ID]: [Concise Task Title]

> Compact spec template for `orca orchestration worker-start --spec-file`.

## 1. Target & Context
- **Task ID / Wave:** `[TASK-xxx]` · `[Wave 1 | Wave 2 (Parallel) | Wave 3]` (`Blocked by: [None | ID]`)
- **Repo / Branch:** `[repo]` · `[base -> working branch]`
- **Goal:** `[1–2 sentences: what to change and why]`

## 2. Scope, Exclusive Ownership & Guardrails
- **Read first:** Repo `AGENTS.md` + `.agent/` (or `.agents/`) `decisions.md` + relevant instructions.
- **Owned Files (Exclusive — safe to edit in this task):** `[explicit list of files/dirs]`
- **Out of Bounds (Do NOT modify — owned by other workers or protected):** `[files/modules NOT to touch]`
- **Frozen Contracts / Constraints:** `[locked API/DTO/schema contracts, security, approval gates]`
- **Circuit Breaker:** Max 2 retries on the same failing step; stop and report clearly instead of editing unrelated files.

## 3. Acceptance Criteria
- [ ] `[Testable AC 1]`
- [ ] `[Testable AC 2]`

## 4. Required Verification (Focused First)
Run after the final edit (from repo `runbook.md`) and report exact commands + observed results:
```bash
# [Focused test/lint/typecheck for touched module; full suite at Wave 3 / before PR]
```

## 5. Delivery & Risk
- **Risk:** `[Two-Way Door | One-Way Door]` · **Spec Sync Needed:** `[Yes (<module>) | No]`
- **Handback:** Self-review full diff (coverage + caller impact), check `git status` & `.gitignore`, then report concise evidence via `worker_done` (do NOT commit/push/merge unless explicitly authorized).

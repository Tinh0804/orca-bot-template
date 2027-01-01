# TASK-12: Add Retry & Timeout Guard to External Webhook Dispatcher

> Framework-agnostic example filled from `task-spec-template.md` for `orca orchestration worker-start --spec-file`.

## 1. Metadata
- **Task ID:** `TASK-12`
- **Priority / Type:** `High` · `feature`
- **Dependencies:** `Blocked by: None` · `Blocks: TASK-13 (Webhook Delivery Metrics)`
- **Target Repo / Base Branch:** `my-service` · `main`
- **Working Branch:** `feat/webhook-retry-timeout-task-12`

## 2. Objective & Context
- **Problem / Why:** Outbound webhook calls currently have no request timeout and fail permanently on transient `5xx`/network errors, causing dropped notifications.
- **Desired Outcome:** Enforce a configurable per-attempt timeout (default `5s`) and bounded exponential backoff retry (max 3 attempts) for retryable failures only (`timeout`, network error, `429`, `5xx`), while failing fast on `4xx` client errors.
- **Source References:** `docs/business/notifications.md` (Section 3.2), `.agent/memory/decisions.md`

## 3. Scope & Guardrails
- **Follow Repo Rules:** Read `AGENTS.md`, `.agent/memory/decisions.md`, and `.agent/instructions/runbook.md` first.
- **Likely Files to Create / Modify:**
  - `src/webhooks/dispatcher.*` — add timeout & bounded retry loop
  - `src/webhooks/dispatcher.test.*` — add unit tests for success, retryable `5xx`/timeout, and non-retryable `400`
- **Out of Bounds (Do NOT Modify):**
  - `migrations/*` — no schema changes in this task
  - `src/auth/*` — unrelated authentication code
- **Constraints / Approval Gates:** Do not introduce new third-party HTTP libraries; keep existing public function signature backward-compatible.

## 4. Acceptance Criteria (Testable)
- [ ] Requests exceeding the configured timeout abort cleanly and are treated as retryable failures.
- [ ] Transient failures (`5xx`, `429`, network/timeout) retry up to 3 attempts total with backoff, then return a structured error with attempt count.
- [ ] Non-retryable `4xx` responses (except `429`) fail immediately on attempt 1 without retrying.
- [ ] Unit tests cover all three paths deterministically without real external network calls.

## 5. Verification Commands (From Repo `.agent/instructions/runbook.md`)
```bash
# Run project lint, typecheck, targeted webhook tests, and build
<lint-command>
<typecheck-command>
<test-command>
<build-command>
```

## 6. Risk & Delivery Instructions
- **Risk Level:** `Two-Way Door` (isolated to webhook dispatcher; no data/schema change).
- **Rollback Plan:** `git revert <commit>` restores single-attempt dispatch.
- **Delivery:** Commit with clear message, run full verification, self-review diff (coverage + caller impact), and report results back to Coordinator (`worker_done`); await review before opening/merging PR.

# Working Method

> General execution workflow for AI agents working in **[PROJECT_NAME]**.
> Scales effort proportionally so small tasks stay fast and complex tasks stay safe.

---

## 1. Effort Routing
- **Small / Clear Tasks** *(1–3 files, low risk, clear scope)*:
  - Check `git status` → read target code & `.agent/memory/decisions.md` → implement → run matching checks from `.agent/instructions/runbook.md` → report.
- **Medium Tasks** *(Multi-file feature or investigation within the project)*:
  - Follow Phases 1–5 concisely (short plan, no unnecessary ceremony).
- **Large / High-Risk Tasks** *(Architecture changes, breaking interfaces, multi-repo or parallel work)*:
  - Follow Phases 1–5 strictly; confirm the plan before editing and ensure independent review before finalizing.

---

## 2. Execution Phases

### Phase 1: Discovery
1. Inspect `git status` so existing uncommitted work is respected.
2. Check `.agent/memory/decisions.md` and any relevant project docs/specs before designing changes.
3. Map existing code, interfaces, and tests around the target area.
4. If requirements are ambiguous or conflict with existing behavior, ask concise clarifying questions first.

### Phase 2: Planning & Risk Check
1. Identify the files to modify and any downstream callers or contracts affected.
2. Check **Approval Gates** in `AGENTS.md`—stop and ask before making irreversible or high-risk changes.
3. Confirm which checks in `.agent/instructions/runbook.md` will verify the change.

### Phase 3: Implementation
1. Follow existing project conventions (`.agent/memory/preferences.md`) and boundaries (`.agent/instructions/architecture.md`).
2. Keep the diff focused; write or update tests alongside the code change where applicable.

### Phase 4: Verification
1. Run all relevant checks **after the final edit** and inspect actual output.
2. Self-review the full diff (ensure no changed file is silently skipped) and note any material behavior impact on existing callers or user workflows.
3. Never claim checks pass based on memory, skipped assertions, or partial runs without stating exact scope.

### Phase 5: Completion & Recording
1. Report concisely: files changed, commands run with observed results, and any open risks.
2. If a new convention or gotcha was established, append a short dated entry to `.agent/memory/decisions.md` (and update project docs if behavior intentionally changed).

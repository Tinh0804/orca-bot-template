# Project Preferences

> Permanent technical conventions and engineering defaults for **[PROJECT_NAME]**.
> Keep this file focused on how code should be written and maintained. Fill in project-specific tooling and rules below.

---

## 1. Project Stack & Tooling (Customize per Project)
- **Language / Runtime:** `[Fill in, e.g. version & runtime]`
- **Package / Build Tool:** `[Fill in]`
- **Test / Lint Tools:** `[Fill in]`
- **Task Tracking:** `[Optional: e.g. Backlog.md / GitHub Issues / None]`

---

## 2. Universal Code & Design Defaults
- **Read before editing:** Inspect existing callers, conventions, and tests in the surrounding code before introducing new patterns or abstractions.
- **Keep changes scoped:** Only modify files needed for the task; avoid unrelated refactors unless requested.
- **Avoid duplication:** Extract shared helpers when non-trivial logic is repeated, and reuse existing project utilities first.
- **Clarity over cleverness:** Prefer small, single-purpose functions, shallow nesting, and explicit error handling over silent fallbacks.
- **Preserve documentation:** Keep existing comments/docstrings unrelated to your change; comment *why* for non-obvious behavior rather than narrating *what*.

---

## 3. Testing & Git Hygiene
- **Behavior-first tests:** Test observable outcomes, edge cases, and failure modes; for bug fixes, add a regression test when feasible.
- **Clean working tree respect:** Check `git status` before starting; never overwrite or revert uncommitted user work.
- **Reviewable diffs:** Keep commits/PRs cohesive with a clear summary of changes, checks run, and potential risks.

---

## 4. Project-Specific Do / Don't (Customize per Project)
- **Do:**
  - `[Add project-specific conventions here]`
- **Don't:**
  - Introduce new external dependencies without checking if existing tooling already covers the need.
  - Suppress checks (`ignore`, `disable`, `skip`) just to make verification pass.
  - `[Add project-specific anti-patterns here]`

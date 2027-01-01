Run a concise weekday engineering status digest (only triggered because the precheck found actionable items).

Target context:
- Repository (optional): [REPO]
- Local workspace (optional): [WORKSPACE]

Task:
1. If `[REPO]` is set, run `gh pr list -R [REPO] --state open --json number,title,url,isDraft,reviewDecision,updatedAt` to list open PRs needing review, fixes, or merge approval.
2. If `[WORKSPACE]` is set and contains `backlog/`, run `backlog task list --plain` inside `[WORKSPACE]` to summarize tasks currently `In Progress`, labeled `needs-fix` or `blocked`, and the next unblocked `To Do` item.
3. Produce a compact bullet summary (under 15 lines) with:
   - **Action Needed Now** (failing/blocked PRs or tasks)
   - **In Progress**
   - **Recommended Next Step**
4. Do NOT mutate code, tasks, or PRs during this digest run.

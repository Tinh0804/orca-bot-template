<!-- api-endpoint-naming-convention -->
# API Endpoint Naming Convention

Mandatory default rules for designing, modifying, or reviewing REST API endpoints (framework-agnostic). If a project already has a consistent established convention, preserve it and never introduce silent breaking changes.

## 1. Core URL & Resource Rules
| Aspect | Rule | Good | Bad |
| :--- | :--- | :--- | :--- |
| **Resources** | Plural nouns, lowercase `kebab-case`, no CRUD verbs, no abbreviations or DB table leaks | `/users`, `/user-profiles`, `/order-items` | `/getUsers`, `/user_profile`, `/DeleteOrder` |
| **Nesting** | Shallow parent-child relationships only (max 2–3 levels); use direct resource IDs when independent | `/projects/:projectId/tasks` | `/orgs/:o/depts/:d/teams/:t/users/:u` |
| **Path params** | Descriptive `camelCase` matching the resource | `/users/:userId`, `/orders/:orderId/items` | `/users/:id1`, `/projects/:x/tasks/:y` |
| **Query params** | Use for filtering, searching, sorting, pagination — never create separate endpoints for these | `GET /orders?status=open&search=abc&sortBy=createdAt&sortOrder=desc&page=1&limit=20` (or `cursor`) | `GET /getActiveOrdersSorted` |
| **Business actions** | Only for domain actions that don't fit CRUD; use `POST` with concise lowercase verb after resource ID | `POST /orders/:orderId/cancel`, `POST /payments/:paymentId/refund` | `POST /users/:userId/update` (use `PATCH`) |
| **Versioning** | Follow project strategy (e.g., `/api/v1/...`); do not bump version without a breaking compatibility need | `/api/v1/users` | Ad-hoc `/v2-users` |

## 2. HTTP Method Semantics
- `GET`: Read resource(s) (safe, idempotent).
- `POST`: Create a resource or execute an explicit state-changing business action.
- `PUT`: Full resource replacement.
- `PATCH`: Partial resource update.
- `DELETE`: Remove a resource.

## 3. Agent Workflow & Review Checklist
1. Inspect existing routes/controllers first — reuse existing resources and prevent duplicate/conflicting endpoints.
2. Never rename, remove, or break existing public endpoints without explicit approval; ask when ambiguity affects compatibility.
3. Verify before finishing:
   - [ ] Plural `kebab-case` nouns, proper HTTP methods, descriptive `camelCase` path params.
   - [ ] Filtering/search/sort/pagination via query params; `POST` only for true domain actions.
   - [ ] Backward compatibility preserved; DTOs, validation, tests, and API docs updated together.
<!-- api-endpoint-naming-convention -->

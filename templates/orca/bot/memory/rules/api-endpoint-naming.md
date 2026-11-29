<!-- api-endpoint-naming-convention -->
# API Endpoint Naming Convention

## 1. General Principles

All AI agents MUST follow these rules when creating, modifying, or reviewing API endpoints.

- Follow RESTful API design principles.
- Use resource-oriented URLs instead of action-oriented URLs.
- Use nouns to represent resources, never verbs for standard CRUD operations.
- Use plural nouns for resource collections.
- Use lowercase letters for all URL paths.
- Use kebab-case for multi-word resource names.
- Use consistent naming conventions across the entire project.
- Prefer simple, predictable, readable, and self-explanatory endpoints.
- Follow existing project conventions when they are already established and consistent.

## 2. HTTP Methods

Use HTTP methods according to their intended semantics:

- `GET`: Retrieve resources.
- `POST`: Create resources or execute explicit business actions.
- `PUT`: Replace an entire resource.
- `PATCH`: Partially update a resource.
- `DELETE`: Delete a resource.

Never use HTTP methods interchangeably without considering their semantics.

## 3. Resource Naming

- Resource names MUST use plural nouns.
- Resource names MUST use lowercase kebab-case.
- Avoid abbreviations unless they are widely recognized.
- Do not include CRUD verbs in resource paths.
- Do not expose database table names or internal implementation details in URLs.

Examples:

GOOD:
- `/users`
- `/user-profiles`
- `/order-items`
- `/payment-methods`

BAD:
- `/getUsers`
- `/createUser`
- `/user_profile`
- `/DeleteOrder`

## 4. Resource Relationships

- Use nested resources when a clear parent-child relationship exists.
- Keep URL hierarchy shallow and understandable.
- Prefer a maximum of 2–3 resource levels.
- Avoid unnecessary nesting.
- Use direct resource identifiers when accessing independently identifiable resources.

Examples:

GOOD:
- `/projects/:projectId/tasks`
- `/orders/:orderId/items`
- `/users/:userId/orders`

BAD:
- `/companies/:companyId/departments/:departmentId/teams/:teamId/members/:memberId`

## 5. Path Parameters

- Use descriptive camelCase names for path parameters.
- Parameter names MUST clearly identify the resource.
- Use consistent identifier naming throughout the project.

Examples:

GOOD:
- `/users/:userId`
- `/projects/:projectId/tasks/:taskId`

BAD:
- `/users/:id1`
- `/projects/:x/tasks/:y`

## 6. Query Parameters

Use query parameters for filtering, searching, sorting, and pagination.

Recommended conventions:

- Filtering: `status`, `categoryId`, `createdAt`
- Searching: `search` or `q`
- Sorting: `sortBy`, `sortOrder`
- Pagination: `page`, `limit`
- Cursor pagination: `cursor`, `limit`

Examples:

- `GET /users?status=active`
- `GET /orders?search=keyword`
- `GET /products?sortBy=createdAt&sortOrder=desc`
- `GET /users?page=1&limit=20`

Do not create separate endpoints for ordinary filtering or sorting requirements.

## 7. Business Actions

Use explicit action endpoints only when an operation represents a meaningful business action that cannot be naturally expressed through standard CRUD operations.

Rules:

- Use POST for state-changing business actions.
- Use concise, meaningful, lowercase action names.
- Place the action after the resource identifier.
- Avoid unnecessary action endpoints for simple updates.
- Ensure the action represents a clear domain operation.

Examples:

GOOD:
- `POST /orders/:orderId/cancel`
- `POST /orders/:orderId/confirm`
- `POST /payments/:paymentId/refund`
- `POST /tasks/:taskId/complete`

BAD:
- `POST /users/:userId/update`
- `POST /products/:productId/change-name`

Use PATCH for ordinary resource updates.

## 8. API Versioning

- Follow the project's existing API versioning strategy.
- If URL-based versioning is used, follow `/api/v1/...`.
- Do not introduce a new API version without a clear compatibility requirement.
- Breaking changes MUST follow the project's versioning policy.

Example:

`/api/v1/users`

## 9. Consistency and Backward Compatibility

- Before creating an endpoint, inspect existing routes and controllers.
- Reuse existing resources and endpoints whenever appropriate.
- Do not create duplicate endpoints with overlapping responsibilities.
- Do not rename or remove existing public endpoints without explicit requirements.
- Consider backward compatibility when modifying existing APIs.
- Do not silently introduce inconsistent naming conventions.

## 10. Framework Independence

These rules apply regardless of the backend framework or programming language, including:

- NestJS
- Express.js
- Fastify
- Go Gin
- Go Fiber
- Spring Boot
- Laravel
- Django REST Framework

Framework-specific decorators, annotations, routing syntax, and file organization MUST follow the existing project architecture.

## 11. AI Agent Responsibilities

Whenever implementing or modifying API endpoints, the AI agent MUST:

1. Inspect the existing API structure and naming conventions.
2. Identify the resource and its business responsibilities.
3. Select the appropriate HTTP method.
4. Design the endpoint according to these rules.
5. Check for duplicate or conflicting routes.
6. Preserve existing API compatibility unless explicitly instructed otherwise.
7. Update related DTOs, validation, documentation, and tests when necessary.
8. Verify that the implementation follows the project's existing architecture.

If a requested endpoint conflicts with these rules:

- Prefer the established project convention when it is consistent.
- If the convention is inconsistent, propose a clear standard.
- Do not silently introduce a breaking API change.
- Ask for clarification when the business requirement is ambiguous or multiple designs have significant compatibility implications.

## 12. Final Review Checklist

Before completing API-related work, verify:

- [ ] Resource names use plural nouns.
- [ ] URLs use lowercase kebab-case.
- [ ] HTTP methods follow their intended semantics.
- [ ] Path parameters use descriptive camelCase.
- [ ] Query parameters are used for filtering, searching, sorting, and pagination.
- [ ] Nested resources represent valid relationships.
- [ ] Business actions are explicit and meaningful.
- [ ] No duplicate or conflicting endpoints are introduced.
- [ ] Existing API compatibility is preserved.
- [ ] Related tests and API documentation are updated.

**IMPORTANT:** These rules are mandatory defaults for all AI agents working on this project. Do not invent new naming conventions when an established project convention already exists.
<!-- api-endpoint-naming-convention -->

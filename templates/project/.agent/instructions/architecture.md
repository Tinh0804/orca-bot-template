# Architecture & Boundaries

> General structural guidelines for **[PROJECT_NAME]**.
> Define your repository's own layout, module ownership, and dependency rules below. Read this file before creating new modules or changing cross-module boundaries.

---

## 1. General Boundary Principles
- **Respect existing structure:** Place new files where similar concerns already live instead of inventing parallel structures.
- **Explicit interfaces:** Communicate across modules through documented public APIs/exports rather than reaching into internal implementation files.
- **Controlled dependencies:** Avoid circular dependencies and keep core/shared logic decoupled from unrelated entrypoints or external drivers where practical.
- **Single source of truth:** Keep shared types, schemas, and constants in one place instead of duplicating definitions across modules.

---

## 2. Project Layout & Module Ownership (Customize per Project)
Fill in the key directories/modules of **[PROJECT_NAME]**:

| Path / Module | Responsibility | Notes / Constraints |
| :--- | :--- | :--- |
| `[e.g., src/core]` | `[Core logic]` | `[Allowed / forbidden imports]` |
| `[e.g., src/adapters]` | `[I/O or integrations]` | `[...]` |

---

## 3. Project-Specific Architecture Rules (Customize per Project)
- `[Describe layering, dependency direction, state management, or integration rules chosen for this project]`
- `[List any frozen/legacy directories that should not be modified without approval]`

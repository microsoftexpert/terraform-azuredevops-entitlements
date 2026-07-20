# SCOPE — `terraform-azuredevops-entitlements`

> **Module type:** `aggregation`  ·  **Provider:** `microsoft/azuredevops` (`>= 1.0, < 2.0`)  ·  **Scope:** organization-scoped

Organization-level access entitlements for users, groups, and service principals (license assignment). Org-scoped — no project_id.

---

## In-scope resources

**No primary `this` resource.** Each resource type is an independently-optional, named `for_each` collection. Callers use any, all, or none of the collections.

- `azuredevops_user_entitlement`
- `azuredevops_group_entitlement`
- `azuredevops_service_principal_entitlement`

## Out-of-scope resources (consumed by ID)

- None — this module is self-contained for its resource family (org-scoped or no cross-module refs).

## Consumes

| Input | Type | Source module |
|---|---|---|
| _(none)_ | — | Organization-scoped; configured via the provider (org URL + auth). |

## Required Azure DevOps scopes / auth

| Scope / Role | PAT scope | Service-principal role | Required for |
|---|---|---|---|
| Member Entitlement Management | Member Entitlement Management (Read & Write) | Project Collection Administrators (or organization Owner) | all three collections (`users`, `groups`, `service_principals`) |
| Graph (read members) | Graph (Read) | Project Collection Administrators | resolving `origin_id` / `origin` references to existing AAD principals |

> ⚠️ This module operates at the **organization / project-collection level**. Managing access levels and adding members requires membership in the **Project Collection Administrators** group (or organization **Owner**). These rights cannot be granted at the project level — confirm the running identity holds the collection-level role before `apply`.
>
> ℹ️ Adding a member with a **paid** license (`express`/`basic`, `advanced`, `professional`) consumes a billable seat. The module defaults every collection to the free **`stakeholder`** license; opt up to a paid license deliberately.

## Emits

| Output | Description | Consumed by |
|---|---|---|
| `<role>_ids` | Maps of entitlement IDs keyed by principal (user/group/service_principal) | downstream modules / audit |
| `ids` | Flattened map of all managed resource IDs | audit / access review |

## Provider gotchas

- **ORGANIZATION-scoped — no `project_id`.** Manages license / access *levels*, not project or security-group membership. Group membership (descriptor-based) is wired by other modules using the `*_descriptors` outputs.
- **`account_license_type`** is a closed set: `advanced`, `earlyAdopter`, `express`, `none`, `professional`, `stakeholder`, plus `basic` (alias of `express`). `earlyAdopter` is an internal Microsoft-only value — do not use it. UI→API mapping: Stakeholder→`stakeholder`, Basic→`express`, Basic + Test Plans→`advanced`, VS Subscriber→`none`+`licensing_source = msdn`. Defaults to `express` in the provider; this module overrides the default to the least-privilege **`stakeholder`**.
- **`licensing_source`** is a closed set: `account` (default), `auto`, `msdn`, `none`, `profile`, `trial`.
- **Principal reference rules** (enforced by `validation {}` blocks):
  - `user_entitlement` — set `principal_name` (UPN/e-mail) **or** the combination `origin_id` + `origin`, not both.
  - `group_entitlement` — set `display_name` (local group) **or** `origin_id` + `origin` (existing AAD group); `display_name` cannot be combined with `origin_id`/`origin`.
  - `service_principal_entitlement` — `origin_id` is **required and IMMUTABLE** (the Entra ID Object ID); changing it forces destroy/recreate.
- **No secret-bearing fields** — entitlements expose only IDs, descriptors, and principal/display names, so no module outputs are `sensitive`.
- **All three resources support `timeouts`** (rendered per collection item).
- **Eventual consistency** — newly added principals may not resolve immediately; a follow-up `plan` after the directory syncs can show transient drift. The longer provider create/update timeout defaults (10–30 min) accommodate this.
- Requires Member Entitlement Management permissions at the **collection** level (see auth table).

## Design decisions

- Aggregation: user/group/service_principal entitlements are independent org-level collections with no dominant resource.
- Org-scoped — no project_id.

---

> Regenerate the RAG index after editing this file: `ingest_internal_standards_azuredevops.py`.

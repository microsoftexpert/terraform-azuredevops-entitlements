# 🔷 Azure DevOps **Entitlements** Terraform Module

> **Organization-level access entitlements for users, groups, and service principals — one deeply-typed boundary that assigns license / access levels across the whole collection, secure-by-default at the free `stakeholder` tier.** Built for azuredevops **v1.x**.

![Terraform](https://img.shields.io/badge/Terraform-%3E%3D1.12-7B42BC)
![azuredevops](https://img.shields.io/badge/azuredevops-1.x-0078D4)
![module](https://img.shields.io/badge/module-v1.0.0-1F6FEB)
![type](https://img.shields.io/badge/type-aggregation-8957E5)
![resources](https://img.shields.io/badge/resources-3-2E7D32)

---

## 🧩 Overview

This module manages **organization-scoped access entitlements** — the license / access level granted to each principal in an Azure DevOps organization (project collection):

- 👤 **User entitlements** — `azuredevops_user_entitlement`, keyed by a caller string
- 👥 **Group entitlements** — `azuredevops_group_entitlement`, applied to all group members
- 🤖 **Service principal entitlements** — `azuredevops_service_principal_entitlement` for Entra ID apps / managed identities
- 🧱 Each principal type is an **independent `for_each` collection** — use any, all, or none
- 🔒 **Secure by default:** every collection defaults to the **free `stakeholder`** license — paid seats (`express`/`basic`, `advanced`, `professional`) are opt-in
- ✅ **Type-as-contract:** closed-set `validation {}` on `account_license_type` / `licensing_source`, and either-or principal-reference rules enforced at plan time

> 💡 **Why it matters:** access levels drive **billing** and **feature access** org-wide. Codifying them here makes seat assignment auditable, reviewable, and reproducible — and the `stakeholder` default means an empty or careless call never silently provisions a paid seat.

---

## ❤️ Support this project

If these Terraform modules have been helpful to you or your organization, I'd appreciate your support in any of the following ways:

- ⭐ **Star this repository** to help others discover this Terraform module.
- 🤝 **Connect with me on LinkedIn:** [linkedin.com/in/microsoftexpert](https://www.linkedin.com/in/microsoftexpert)
- ☕ **Buy me a coffee:** [buymeacoffee.com/microsoftexpert](https://buymeacoffee.com/microsoftexpert)

Whether it's a star, a professional connection, or a coffee, every gesture helps keep these modules actively maintained and continually improving. Thank you for being part of the community!

---

## 🗺️ Where this fits in the family

`terraform-azuredevops-entitlements` is **organization-scoped** — unlike most of the suite, it takes **no `project_id`**. It assigns license levels; its `*_descriptors` outputs feed identity/membership modules.

```mermaid
flowchart TD
 subgraph ORG["Azure DevOps Organization (collection scope)"]
 ENT["terraform-azuredevops-entitlements<br/>(org-scoped · no project_id)"]
 AGENT["terraform-azuredevops-agent-pool"]
 EXT["terraform-azuredevops-extension"]
 end

 PROJ["terraform-azuredevops-project<br/>(project_id)"]
 GROUP["terraform-azuredevops-group"]
 TEAM["terraform-azuredevops-team"]

 ENT -. "descriptors".-> GROUP
 ENT -. "license levels".-> TEAM
 PROJ --> GROUP
 PROJ --> TEAM

 style ENT fill:#8957E5,color:#fff
 style PROJ fill:#0078D4,color:#fff
```

---

## 🧬 What this module builds

This is an **aggregation** module — there is **no primary `this` resource**. Three peer collections render independently; an unused collection's map defaults to `{}` and creates nothing.

```mermaid
flowchart LR
 subgraph M["terraform-azuredevops-entitlements (aggregation · no this)"]
 U["azuredevops_user_entitlement.user<br/>for_each var.users"]
 G["azuredevops_group_entitlement.group<br/>for_each var.groups"]
 S["azuredevops_service_principal_entitlement.service_principal<br/>for_each var.service_principals"]
 end

 VU["var.users {}"] --> U
 VG["var.groups {}"] --> G
 VS["var.service_principals {}"] --> S

 U --> OU["user_ids / user_descriptors"]
 G --> OG["group_ids / group_descriptors / group_principal_names"]
 S --> OS["service_principal_ids / _descriptors / _display_names"]
 U --> IDS["ids (flattened)"]
 G --> IDS
 S --> IDS

 style U fill:#8957E5,color:#fff
 style G fill:#8957E5,color:#fff
 style S fill:#8957E5,color:#fff
```

**Resource inventory**

- `azuredevops_user_entitlement.user` — `for_each = var.users`
- `azuredevops_group_entitlement.group` — `for_each = var.groups`
- `azuredevops_service_principal_entitlement.service_principal` — `for_each = var.service_principals`

---

## ✅ Provider / Versions

| Requirement | Version |
|---|---|
| Terraform | `>= 1.12.0` |
| `microsoft/azuredevops` | `>= 1.0, < 2.0` (current GA line v1.15.x) |

The module declares the provider **requirement** only — it configures **no** `provider {}` block. The root module supplies the organization URL and auth (PAT or Azure AD service principal).

---

## 🔑 Required Azure DevOps Scopes / Auth

| Scope / Role | PAT scope | Service-principal role | Required for |
|---|---|---|---|
| **Member Entitlement Management** | Member Entitlement Management (**Read & Write**) | **Project Collection Administrators** (or organization **Owner**) | all three collections (`users`, `groups`, `service_principals`) |
| **Graph (read members)** | Graph (**Read**) | Project Collection Administrators | resolving `origin_id` / `origin` to existing AAD principals |

> ⚠️ This module operates at the **organization / project-collection level**. Adding members and changing access levels requires membership in the **Project Collection Administrators** group (or organization **Owner**) — these rights **cannot be granted at the project level**. Confirm the running identity holds the collection-level role before `apply`.
>
> ℹ️ A **paid** license (`express`/`basic`, `advanced`, `professional`) consumes a billable seat on assignment. The module defaults every collection to the **free `stakeholder`** license; opt up deliberately.

---

## 📁 Module Structure

```
terraform-azuredevops-entitlements/
├── providers.tf # Terraform >= 1.12, azuredevops >= 1.0,< 2.0 — no provider{} block
├── variables.tf # users / groups / service_principals maps (deeply typed, validated)
├── main.tf # three named for_each collections — no `this`
├── outputs.tf # per-role maps + flattened `ids`
├── SCOPE.md # cross-module contract + required scopes / auth
└── README.md
```

---

## ⚙️ Quick Start

```hcl
module "entitlements" {
  source = "git::https://github.com/microsoftexpert/terraform-azuredevops-entitlements?ref=v1.0.0"

  users = {
    casey = {
      principal_name = "casey.wood@financialpartners.com"
      # account_license_type defaults to "stakeholder" (free)
    }
  }
}
```

> ℹ️ **Organization-scoped** — no `project_id`. The organization URL and auth come from the provider configured in the root module.

---

## 🔌 Cross-Module Contract

### Consumes

| Input | Type | Source module |
|---|---|---|
| _(none)_ | — | Organization-scoped; configured via the provider (org URL + auth). |

### Emits

| Output | Description | Consumed by |
|---|---|---|
| `user_ids` | Map of `users` key → entitlement ID | audit / access review |
| `user_descriptors` | Map of `users` key → graph descriptor | group membership wiring |
| `group_ids` | Map of `groups` key → entitlement ID | audit / access review |
| `group_descriptors` | Map of `groups` key → graph descriptor | group membership wiring |
| `group_principal_names` | Map of `groups` key → resolved principal name | audit |
| `service_principal_ids` | Map of `service_principals` key → entitlement ID | audit / access review |
| `service_principal_descriptors` | Map of `service_principals` key → graph descriptor | group membership wiring |
| `service_principal_display_names` | Map of `service_principals` key → resolved display name | audit |
| `ids` | Flattened map of every managed ID, keyed `"<role>/<key>"` | audit / access review |

> Primary outputs are `id`-shaped maps. No output is `sensitive` — entitlements carry no secrets.

---

## 📚 Example Library

<details>
<summary><b>1 · Single user — free Stakeholder (default)</b></summary>

```hcl
module "entitlements" {
  source = "git::https://github.com/microsoftexpert/terraform-azuredevops-entitlements?ref=v1.0.0"

  users = {
    casey = { principal_name = "casey.wood@financialpartners.com" }
  }
}
```
</details>

<details>
<summary><b>2 · Paid Basic (express) user</b></summary>

```hcl
users = {
  builder = {
    principal_name       = "build.svc@financialpartners.com"
    account_license_type = "express" # "basic" is an accepted alias
  }
}
```
</details>

<details>
<summary><b>3 · Basic + Test Plans user</b></summary>

```hcl
users = {
  qa_lead = {
    principal_name       = "qa.lead@financialpartners.com"
    account_license_type = "advanced"
  }
}
```
</details>

<details>
<summary><b>4 · Visual Studio subscriber (license source = msdn)</b></summary>

```hcl
users = {
  vs_dev = {
    principal_name       = "vs.dev@financialpartners.com"
    account_license_type = "none"
    licensing_source     = "msdn"
  }
}
```
</details>

<details>
<summary><b>5 · Cross-tenant AAD user by origin_id + origin</b></summary>

```hcl
users = {
  partner = {
    origin_id            = "00000000-0000-0000-0000-000000000000"
    origin               = "aad"
    account_license_type = "stakeholder"
  }
}
```

> A user is referenced by `principal_name` **or** `origin_id` + `origin` — not both.
</details>

<details>
<summary><b>6 · Many users in one map</b></summary>

```hcl
users = {
  alice = { principal_name = "alice@financialpartners.com", account_license_type = "express" }
  bob   = { principal_name = "bob@financialpartners.com" } # stakeholder
  carol = { principal_name = "carol@financialpartners.com", account_license_type = "advanced" }
}
```
</details>

<details>
<summary><b>7 · Local group entitlement by display name</b></summary>

```hcl
groups = {
  engineers = {
    display_name         = "Engineering"
    account_license_type = "express"
  }
}
```

> `display_name` cannot be combined with `origin_id`/`origin`.
</details>

<details>
<summary><b>8 · Existing AAD group by origin_id + origin</b></summary>

```hcl
groups = {
  platform = {
    origin               = "aad"
    origin_id            = "11111111-1111-1111-1111-111111111111"
    account_license_type = "express"
  }
}
```
</details>

<details>
<summary><b>9 · Service principal entitlement (Entra ID app / MI)</b></summary>

```hcl
service_principals = {
  ci_runner = {
    origin_id            = "22222222-2222-2222-2222-222222222222" # Entra ID Object ID — IMMUTABLE
    origin               = "aad"
    account_license_type = "express"
  }
}
```
</details>

<details>
<summary><b>10 · Per-item operation timeouts</b></summary>

```hcl
groups = {
  big_aad_group = {
    origin    = "aad"
    origin_id = "33333333-3333-3333-3333-333333333333"
    timeouts = {
      create = "30m"
      delete = "30m"
    }
  }
}
```
</details>

<details>
<summary><b>11 · All three collections together</b></summary>

```hcl
module "entitlements" {
  source = "git::https://github.com/microsoftexpert/terraform-azuredevops-entitlements?ref=v1.0.0"

  users = {
    casey = { principal_name = "casey.wood@financialpartners.com", account_license_type = "express" }
  }

  groups = {
    engineers = { display_name = "Engineering", account_license_type = "express" }
  }

  service_principals = {
    ci_runner = { origin_id = "22222222-2222-2222-2222-222222222222", origin = "aad", account_license_type = "express" }
  }
}
```
</details>

<details>
<summary><b>12 · Cross-module wiring — descriptors into a group module</b></summary>

```hcl
module "entitlements" {
  source = "git::https://github.com/microsoftexpert/terraform-azuredevops-entitlements?ref=v1.0.0"

  users = {
    casey = { principal_name = "casey.wood@financialpartners.com", account_license_type = "express" }
  }
}

# Downstream identity module consumes the graph descriptor emitted here.
module "group" {
  source  = "git::https://github.com/microsoftexpert/terraform-azuredevops-group?ref=v1.0.0"
  members = [module.entitlements.user_descriptors["casey"]]
}
```
</details>

<details>
<summary><b>13 · Audit roll-up via the flattened <code>ids</code> output</b></summary>

```hcl
output "all_entitlement_ids" {
  value = module.entitlements.ids
  # => { "user/casey" = "...", "group/engineers" = "...", "service_principal/ci_runner" = "..." }
}
```
</details>

<details>
<summary><b>14 · End-to-end composition (mandatory finale)</b></summary>

```hcl
locals {
  basic_users = {
    casey = "casey.wood@financialpartners.com"
    alice = "alice@financialpartners.com"
  }
}

module "entitlements" {
  source = "git::https://github.com/microsoftexpert/terraform-azuredevops-entitlements?ref=v1.0.0"

  users = {
    for k, upn in local.basic_users : k => {
      principal_name       = upn
      account_license_type = "express"
    }
  }

  groups = {
    engineering = { display_name = "Engineering", account_license_type = "express" }
    auditors    = { display_name = "Auditors" } # stakeholder (free)
  }

  service_principals = {
    terraform_runner = {
      origin_id            = "22222222-2222-2222-2222-222222222222"
      origin               = "aad"
      account_license_type = "express"
    }
  }
}

# Wire the platform team off the emitted descriptors + license maps.
module "team" {
  source             = "git::https://github.com/microsoftexpert/terraform-azuredevops-team?ref=v1.0.0"
  project_id         = module.project.project_id
  member_descriptors = values(module.entitlements.user_descriptors)
}
```
</details>

---

## 📥 Inputs

<details>
<summary><b>Full object schemas</b></summary>

```hcl
# All three variables default to {} — each collection is independently optional.

variable "users" {
  type = map(object({
    principal_name       = optional(string) # UPN / e-mail
    origin_id            = optional(string) # sid / object id / GUID (cross-tenant AAD)
    origin               = optional(string) # source provider for origin_id (e.g. "aad")
    account_license_type = optional(string, "stakeholder")
    licensing_source     = optional(string, "account")
    timeouts = optional(object({
      create = optional(string)
      read   = optional(string)
      update = optional(string)
      delete = optional(string)
    }), {})
  }))
  default = {}
}

variable "groups" {
  type = map(object({
    display_name         = optional(string) # local group name (XOR origin_id/origin)
    origin_id            = optional(string) # existing AAD group id
    origin               = optional(string)
    account_license_type = optional(string, "stakeholder")
    licensing_source     = optional(string, "account")
    timeouts = optional(object({
      create = optional(string)
      read   = optional(string)
      update = optional(string)
      delete = optional(string)
    }), {})
  }))
  default = {}
}

variable "service_principals" {
  type = map(object({
    origin_id            = string # REQUIRED, IMMUTABLE — Entra ID Object ID
    origin               = optional(string)
    account_license_type = optional(string, "stakeholder")
    licensing_source     = optional(string, "account")
    timeouts = optional(object({
      create = optional(string)
      read   = optional(string)
      update = optional(string)
      delete = optional(string)
    }), {})
  }))
  default = {}
}
```

**Closed value sets (validated):**

- `account_license_type` → `advanced`, `earlyAdopter`, `express`, `none`, `professional`, `stakeholder`, `basic` (alias of `express`). `earlyAdopter` is Microsoft-internal — avoid.
- `licensing_source` → `account`, `auto`, `msdn`, `none`, `profile`, `trial`.

**Either-or rules (validated):**

- `users[*]` — `principal_name` **or** `origin_id` must be set.
- `groups[*]` — `display_name` **or** `origin_id` must be set.

</details>

---

## 🧾 Outputs

| Output | Description | Sensitive |
|---|---|---|
| `user_ids` | Map of `users` key → entitlement ID | no |
| `user_descriptors` | Map of `users` key → graph descriptor | no |
| `group_ids` | Map of `groups` key → entitlement ID | no |
| `group_descriptors` | Map of `groups` key → graph descriptor | no |
| `group_principal_names` | Map of `groups` key → principal name | no |
| `service_principal_ids` | Map of `service_principals` key → entitlement ID | no |
| `service_principal_descriptors` | Map of `service_principals` key → graph descriptor | no |
| `service_principal_display_names` | Map of `service_principals` key → display name | no |
| `ids` | Flattened map keyed `"<role>/<key>"` of all IDs | no |

> No secret-bearing fields exist on entitlement resources, so no output is `sensitive`. Every output is a **map keyed by your collection key** — an unused collection yields `{}`, never an error.

---

## 🧠 Architecture Notes

- **Organization scope, not project scope.** Entitlements live at the project-collection level. There is **no `project_id`** — this is the deliberate exception to the suite's project-wired convention.
- **Access level ≠ permission ≠ membership.** This module sets the *access level* (license), which controls billing and broad feature access. Object-level permissions and security-group membership are managed by other modules; wire them with the `*_descriptors` outputs.
- **License → billing mapping** (UI → API): Stakeholder→`stakeholder`, Basic→`express`, Basic + Test Plans→`advanced`, Visual Studio subscriber→`none` + `licensing_source = msdn`. A paid level consumes a billable seat on assignment.
- **Immutable fields.** `service_principals[*].origin_id` is immutable — changing it forces destroy/recreate of that entitlement.
- **Principal reference is exclusive.** A user/group is identified either by name (`principal_name`/`display_name`) or by `origin_id` + `origin`, never both — enforced at plan time.
- **Eventual consistency.** Newly added principals (especially fresh AAD members) may not resolve instantly; the provider's longer create/update timeouts (10–30 min) accommodate directory sync. A re-`plan` after sync clears transient drift.
- **No secrets.** Entitlements expose only IDs, descriptors, and names — no `sensitive` surface.

---

## 🧱 Design Principles

- **Aggregation, no `this`** — three independent, equally-weighted collections behind one boundary.
- **Type-as-contract** — deeply-typed `map(object)`, `optional` defaults, closed-set + either-or `validation {}`.
- **Secure by default** — every collection defaults to the free `stakeholder` license; paid seats are explicit.
- **Total renderer** — `main.tf` is a thin projection with `try(x, null)` on optional fields and guarded `dynamic "timeouts"` blocks.
- **Composable** — declares the provider requirement, configures none; pinned by tag.

---

## 🚀 Runbook

```powershell
cd C:\GitHubCode\newazuredevopsmodules\terraform-azuredevops-entitlements
terraform init -backend=false
terraform validate
terraform fmt -check
```

> `terraform plan` / `apply` require live organization credentials (org URL + PAT, or an Azure AD service principal) with **Member Entitlement Management** rights at the **collection** level. Test against a **non-production** organization — never production.

---

## 🧪 Testing

- ✅ `terraform init -backend=false` — provider resolves
- ✅ `terraform validate` — configuration valid
- ✅ `terraform fmt -check` — no formatting drift
- 🔁 Live `plan`/`apply` only against a non-production org with a dedicated identity holding the required scopes

---

## 💬 Example Output

```text
Outputs:

user_ids = {
 "casey" = "aad.a1b2c3d4-...."
}
group_ids = {
 "engineering" = "aad.99887766-...."
}
ids = {
 "group/engineering" = "aad.99887766-...."
 "service_principal/ci_runner" = "aad.55443322-...."
 "user/casey" = "aad.a1b2c3d4-...."
}
```

---

## 🔍 Troubleshooting

| Symptom | Likely cause | Fix |
|---|---|---|
| `401`/`403` on apply | Identity lacks **Member Entitlement Management (Read & Write)** | Add the identity to **Project Collection Administrators** (or org Owner); re-scope the PAT |
| `TF400813` / cannot resolve principal | `principal_name`/`origin_id` not found in the directory | Verify the UPN or Entra ID Object ID; ensure the member exists/synced before apply |
| "scope not found" / project error | Treating this as project-scoped | This module is **org-scoped** — do **not** pass `project_id`; check the provider's `org_service_url` |
| Plan shows drift right after apply | **Eventual consistency** of new directory members | Re-run `plan` after directory sync; raise per-item `timeouts` if creates time out |
| Unexpected paid-seat charges | A paid `account_license_type` set explicitly | Confirm intended level; default `stakeholder` is free |
| `service_principal` recreated unexpectedly | `origin_id` changed (immutable) | Restore the original Object ID; treat SP entitlements as fixed-identity |
| Validation error on license/source | Value outside the closed set | Use a documented `account_license_type` / `licensing_source` value |

---

## 🔗 Related Docs

- [About access levels (Microsoft Learn)](https://learn.microsoft.com/azure/devops/organizations/security/access-levels)
- [Programmatic mapping of access levels](https://learn.microsoft.com/azure/devops/organizations/security/access-levels#programmatic-mapping-of-access-levels)
- [Manage organization or collection-level permissions](https://learn.microsoft.com/azure/devops/organizations/security/change-organization-collection-level-permissions)
- [azuredevops_user_entitlement](https://registry.terraform.io/providers/microsoft/azuredevops/latest/docs/resources/user_entitlement)
- [azuredevops_group_entitlement](https://registry.terraform.io/providers/microsoft/azuredevops/latest/docs/resources/group_entitlement)
- [azuredevops_service_principal_entitlement](https://registry.terraform.io/providers/microsoft/azuredevops/latest/docs/resources/service_principal_entitlement)
- `SCOPE.md` — cross-module contract and required scopes / auth

---

> 💙 *"Infrastructure as Code should be standardized, consistent, and secure."*

###############################################################################
# tf_mod_azuredevops_entitlements — variables
#
# AGGREGATION module — ORGANIZATION-scoped. No primary `this` resource and no
# project_id: entitlements assign organization-level access (license) levels to
# principals. Each resource type is an independently-optional, named for_each
# collection keyed by a caller-supplied stable string. Use any, all, or none.
###############################################################################

variable "users" {
 description = <<EOT
Map of organization user entitlements, keyed by a caller-supplied stable string.

Reference a user by `principal_name` (the UPN / e-mail) OR by the combination of
`origin_id` + `origin` — not both.

{
 "<key>" = {
 principal_name = optional(string) # UPN / e-mail of the graph member (e.g. "user@contoso.com")
 origin_id = optional(string) # sid / object id / GUID from the source provider (for cross-tenant AAD members)
 origin = optional(string) # source provider for origin_id (e.g. "aad", "msa")
 account_license_type = optional(string, "stakeholder") # advanced | earlyAdopter | express | none | professional | stakeholder | basic (alias of express)
 licensing_source = optional(string, "account") # account | auto | msdn | none | profile | trial
 timeouts = optional(object({
 create = optional(string)
 read = optional(string)
 update = optional(string)
 delete = optional(string)
 }), {})
 }
}

NOTE: defaults to the least-privilege `stakeholder` (free) license — opt up to a
paid license (`express`/`basic`, `professional`, `advanced`) explicitly.
EOT

 type = map(object({
 principal_name = optional(string)
 origin_id = optional(string)
 origin = optional(string)
 account_license_type = optional(string, "stakeholder")
 licensing_source = optional(string, "account")
 timeouts = optional(object({
 create = optional(string)
 read = optional(string)
 update = optional(string)
 delete = optional(string)
 }), {})
 }))
 default = {}

 validation {
 condition = alltrue([
 for k, v in var.users:
 contains(["advanced", "earlyAdopter", "express", "none", "professional", "stakeholder", "basic"], v.account_license_type)
 ])
 error_message = "users[*].account_license_type must be one of: advanced, earlyAdopter, express, none, professional, stakeholder, basic."
 }

 validation {
 condition = alltrue([
 for k, v in var.users:
 contains(["account", "auto", "msdn", "none", "profile", "trial"], v.licensing_source)
 ])
 error_message = "users[*].licensing_source must be one of: account, auto, msdn, none, profile, trial."
 }

 validation {
 condition = alltrue([
 for k, v in var.users:
 (try(v.principal_name, null) != null) || (try(v.origin_id, null) != null)
 ])
 error_message = "Each users entry must set either principal_name or origin_id (with origin)."
 }
}

variable "groups" {
 description = <<EOT
Map of organization group entitlements, keyed by a caller-supplied stable string.

Reference an Azure DevOps local group by `display_name`, OR an existing Azure AD
group by the combination of `origin_id` + `origin` — `display_name` cannot be set
together with `origin_id`/`origin`.

{
 "<key>" = {
 display_name = optional(string) # name shown in the Azure DevOps UI (local group)
 origin_id = optional(string) # sid / object id / GUID of an existing AAD group
 origin = optional(string) # source provider for origin_id (e.g. "aad")
 account_license_type = optional(string, "stakeholder") # advanced | earlyAdopter | express | none | professional | stakeholder | basic (alias of express)
 licensing_source = optional(string, "account") # account | auto | msdn | none | profile | trial
 timeouts = optional(object({
 create = optional(string)
 read = optional(string)
 update = optional(string)
 delete = optional(string)
 }), {})
 }
}

NOTE: the group's license is applied to its members. Defaults to the
least-privilege `stakeholder` (free) license — opt up explicitly.
EOT

 type = map(object({
 display_name = optional(string)
 origin_id = optional(string)
 origin = optional(string)
 account_license_type = optional(string, "stakeholder")
 licensing_source = optional(string, "account")
 timeouts = optional(object({
 create = optional(string)
 read = optional(string)
 update = optional(string)
 delete = optional(string)
 }), {})
 }))
 default = {}

 validation {
 condition = alltrue([
 for k, v in var.groups:
 contains(["advanced", "earlyAdopter", "express", "none", "professional", "stakeholder", "basic"], v.account_license_type)
 ])
 error_message = "groups[*].account_license_type must be one of: advanced, earlyAdopter, express, none, professional, stakeholder, basic."
 }

 validation {
 condition = alltrue([
 for k, v in var.groups:
 contains(["account", "auto", "msdn", "none", "profile", "trial"], v.licensing_source)
 ])
 error_message = "groups[*].licensing_source must be one of: account, auto, msdn, none, profile, trial."
 }

 validation {
 condition = alltrue([
 for k, v in var.groups:
 (try(v.display_name, null) != null) || (try(v.origin_id, null) != null)
 ])
 error_message = "Each groups entry must set either display_name or origin_id (with origin)."
 }
}

variable "service_principals" {
 description = <<EOT
Map of organization service principal entitlements, keyed by a caller-supplied
stable string.

{
 "<key>" = {
 origin_id = string # REQUIRED. Object ID of the service principal in Entra ID. IMMUTABLE — changing forces recreate.
 origin = optional(string) # source provider for origin_id (e.g. "aad")
 account_license_type = optional(string, "stakeholder") # advanced | earlyAdopter | express | none | professional | stakeholder | basic (alias of express)
 licensing_source = optional(string, "account") # account | auto | msdn | none | profile | trial
 timeouts = optional(object({
 create = optional(string)
 read = optional(string)
 update = optional(string)
 delete = optional(string)
 }), {})
 }
}

NOTE: defaults to the least-privilege `stakeholder` (free) license — opt up
explicitly.
EOT

 type = map(object({
 origin_id = string
 origin = optional(string)
 account_license_type = optional(string, "stakeholder")
 licensing_source = optional(string, "account")
 timeouts = optional(object({
 create = optional(string)
 read = optional(string)
 update = optional(string)
 delete = optional(string)
 }), {})
 }))
 default = {}

 validation {
 condition = alltrue([
 for k, v in var.service_principals:
 contains(["advanced", "earlyAdopter", "express", "none", "professional", "stakeholder", "basic"], v.account_license_type)
 ])
 error_message = "service_principals[*].account_license_type must be one of: advanced, earlyAdopter, express, none, professional, stakeholder, basic."
 }

 validation {
 condition = alltrue([
 for k, v in var.service_principals:
 contains(["account", "auto", "msdn", "none", "profile", "trial"], v.licensing_source)
 ])
 error_message = "service_principals[*].licensing_source must be one of: account, auto, msdn, none, profile, trial."
 }
}

###############################################################################
# tf_mod_azuredevops_entitlements — main
#
# AGGREGATION module: no primary `this`. Each resource type is an independent,
# named for_each collection over a caller-keyed map. ORGANIZATION-scoped — no
# project_id. main.tf is a thin, total renderer of the typed input.
###############################################################################

# --- User entitlements -------------------------------------------------------
resource "azuredevops_user_entitlement" "user" {
 for_each = var.users

 principal_name = try(each.value.principal_name, null)
 origin_id = try(each.value.origin_id, null)
 origin = try(each.value.origin, null)
 account_license_type = each.value.account_license_type
 licensing_source = each.value.licensing_source

 dynamic "timeouts" {
 for_each = length([for k, v in each.value.timeouts: v if v != null]) > 0 ? [each.value.timeouts]: []
 content {
 create = try(timeouts.value.create, null)
 read = try(timeouts.value.read, null)
 update = try(timeouts.value.update, null)
 delete = try(timeouts.value.delete, null)
 }
 }
}

# --- Group entitlements ------------------------------------------------------
resource "azuredevops_group_entitlement" "group" {
 for_each = var.groups

 display_name = try(each.value.display_name, null)
 origin_id = try(each.value.origin_id, null)
 origin = try(each.value.origin, null)
 account_license_type = each.value.account_license_type
 licensing_source = each.value.licensing_source

 dynamic "timeouts" {
 for_each = length([for k, v in each.value.timeouts: v if v != null]) > 0 ? [each.value.timeouts]: []
 content {
 create = try(timeouts.value.create, null)
 read = try(timeouts.value.read, null)
 update = try(timeouts.value.update, null)
 delete = try(timeouts.value.delete, null)
 }
 }
}

# --- Service principal entitlements ------------------------------------------
resource "azuredevops_service_principal_entitlement" "service_principal" {
 for_each = var.service_principals

 origin_id = each.value.origin_id
 origin = try(each.value.origin, null)
 account_license_type = each.value.account_license_type
 licensing_source = each.value.licensing_source

 dynamic "timeouts" {
 for_each = length([for k, v in each.value.timeouts: v if v != null]) > 0 ? [each.value.timeouts]: []
 content {
 create = try(timeouts.value.create, null)
 read = try(timeouts.value.read, null)
 update = try(timeouts.value.update, null)
 delete = try(timeouts.value.delete, null)
 }
 }
}

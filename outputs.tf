###############################################################################
# tf_mod_azuredevops_entitlements — outputs
#
# Aggregation outputs are maps keyed by the caller's collection key. An unused
# collection yields an empty map {}, never an error. No secret-bearing fields —
# entitlements expose only IDs, descriptors, and principal/display names.
###############################################################################

# --- User entitlements -------------------------------------------------------
output "user_ids" {
 description = "Map of users key → user entitlement ID."
 value = { for k, v in azuredevops_user_entitlement.user: k => v.id }
}

output "user_descriptors" {
 description = "Map of users key → graph descriptor (use to wire group memberships)."
 value = { for k, v in azuredevops_user_entitlement.user: k => v.descriptor }
}

# --- Group entitlements ------------------------------------------------------
output "group_ids" {
 description = "Map of groups key → group entitlement ID."
 value = { for k, v in azuredevops_group_entitlement.group: k => v.id }
}

output "group_descriptors" {
 description = "Map of groups key → graph descriptor (use to wire group memberships)."
 value = { for k, v in azuredevops_group_entitlement.group: k => v.descriptor }
}

output "group_principal_names" {
 description = "Map of groups key → principal name of the group graph member."
 value = { for k, v in azuredevops_group_entitlement.group: k => v.principal_name }
}

# --- Service principal entitlements ------------------------------------------
output "service_principal_ids" {
 description = "Map of service_principals key → service principal entitlement ID."
 value = { for k, v in azuredevops_service_principal_entitlement.service_principal: k => v.id }
}

output "service_principal_descriptors" {
 description = "Map of service_principals key → graph descriptor (use to wire group memberships)."
 value = { for k, v in azuredevops_service_principal_entitlement.service_principal: k => v.descriptor }
}

output "service_principal_display_names" {
 description = "Map of service_principals key → resolved service principal display name."
 value = { for k, v in azuredevops_service_principal_entitlement.service_principal: k => v.display_name }
}

# --- Flattened roll-up -------------------------------------------------------
output "ids" {
 description = "Flattened map of every managed entitlement ID, keyed by \"<role>/<key>\" (role = user | group | service_principal)."
 value = merge({ for k, v in azuredevops_user_entitlement.user: "user/${k}" => v.id },
 { for k, v in azuredevops_group_entitlement.group: "group/${k}" => v.id },
 { for k, v in azuredevops_service_principal_entitlement.service_principal: "service_principal/${k}" => v.id },)
}

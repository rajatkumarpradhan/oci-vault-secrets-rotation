output "dynamic_group_id" {
  value = oci_identity_dynamic_group.rotators.id
}

output "test_surface" {
  value = {
    statements = length(oci_identity_policy.rotation.statements)
    scoped     = alltrue([for s in oci_identity_policy.rotation.statements : can(regex("secret-rotation-functions", s))])
  }
}

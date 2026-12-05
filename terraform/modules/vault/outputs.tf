output "secret_id" {
  value = oci_vault_secret.app_db_password.id
}

output "vault_id" {
  value = oci_kms_vault.this.id
}

output "test_surface" {
  value = {
    rotation_on   = one([for r in oci_vault_secret.app_db_password.rotation_config : r.is_scheduled_rotation_enabled])
    interval      = one([for r in oci_vault_secret.app_db_password.rotation_config : r.rotation_interval])
    target_type   = one([for r in oci_vault_secret.app_db_password.rotation_config : one([for t in r.target_system_details : t.target_system_type])])
    blocked       = one([for r in oci_vault_secret.app_db_password.secret_rules : r.is_secret_content_retrieval_blocked_on_expiry])
    key_algorithm = one([for k in oci_kms_key.master.key_shape : k.algorithm])
    content_type  = one([for c in oci_vault_secret.app_db_password.secret_content : c.content_type])
  }
}

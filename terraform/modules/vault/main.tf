resource "oci_kms_vault" "this" {
  compartment_id = var.compartment_ocid
  display_name   = "secrets-rotation-vault"
  vault_type     = "DEFAULT"
}

resource "oci_kms_key" "master" {
  compartment_id      = var.compartment_ocid
  display_name        = "secrets-master-key"
  management_endpoint = oci_kms_vault.this.management_endpoint
  key_shape {
    algorithm = "AES"
    length    = 32
  }
}

resource "oci_vault_secret" "app_db_password" {
  compartment_id = var.compartment_ocid
  vault_id       = oci_kms_vault.this.id
  key_id         = oci_kms_key.master.id
  secret_name    = "app-db-password"
  description    = "Rotated application database password (placeholder content)"

  secret_content {
    content_type = "BASE64"
    content      = base64encode("CHANGE-ME-placeholder")
    stage        = "CURRENT"
  }

  rotation_config {
    is_scheduled_rotation_enabled = true
    rotation_interval             = "P30D"
    target_system_details {
      target_system_type = "FUNCTION"
      function_id        = var.rotation_function_id
    }
  }

  secret_rules {
    rule_type                                     = "SECRET_EXPIRY_RULE"
    secret_version_expiry_interval                = "P90D"
    is_secret_content_retrieval_blocked_on_expiry = true
  }

  freeform_tags = {
    project = "oci-vault-secrets-rotation"
  }
}

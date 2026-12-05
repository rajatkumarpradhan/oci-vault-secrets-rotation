mock_provider "oci" {}

variables {
  region           = "ap-mumbai-1"
  tenancy_ocid     = "ocid1.tenancy.oc1..tftest"
  compartment_ocid = "ocid1.compartment.oc1..tftest"
  alarm_email      = "tftest@example.com"
  rotator_image    = "bom.ocir.io/tftestns/secrets/rotator:1.0.0"
}

run "rotation_enabled_30d" {
  command = plan
  assert {
    condition     = module.vault.test_surface.rotation_on && module.vault.test_surface.interval == "P30D"
    error_message = "secret must rotate on a 30-day schedule"
  }
}

run "rotation_target_is_function" {
  command = plan
  assert {
    condition     = module.vault.test_surface.target_type == "FUNCTION"
    error_message = "rotation must target the function"
  }
}

run "retrieval_blocked_on_expiry" {
  command = plan
  assert {
    condition     = module.vault.test_surface.blocked
    error_message = "content retrieval must be blocked once expired"
  }
}

run "key_is_aes" {
  command = plan
  assert {
    condition     = module.vault.test_surface.key_algorithm == "AES"
    error_message = "master key must be AES"
  }
}

run "content_is_base64" {
  command = plan
  assert {
    condition     = module.vault.test_surface.content_type == "BASE64"
    error_message = "secret content must be base64-encoded"
  }
}

run "rotation_fn_small_and_private" {
  command = plan
  assert {
    condition     = tonumber(module.rotation_fn.test_surface.memory_mb) <= 128 && module.rotation_fn.test_surface.source_type == "CONTAINER_IMAGE"
    error_message = "rotation function must be a small container image"
  }
  assert {
    condition     = module.network.test_surface.private_subnet
    error_message = "rotation function subnet must be private"
  }
}

run "alarm_and_iam_wired" {
  command = apply
  assert {
    condition     = module.monitoring.test_surface.severity == "CRITICAL" && module.monitoring.test_surface.namespace == "oci_faas" && module.monitoring.test_surface.enabled
    error_message = "alarm must be CRITICAL on oci_faas and enabled"
  }
  assert {
    condition     = module.monitoring.test_surface.dest_is_topic
    error_message = "alarm destination must be the ONS topic"
  }
  assert {
    condition     = tonumber(module.iam.test_surface.statements) == 3 && module.iam.test_surface.scoped
    error_message = "IAM policy must hold three dynamic-group-scoped statements"
  }
}

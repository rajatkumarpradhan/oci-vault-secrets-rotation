resource "oci_functions_application" "rotation" {
  compartment_id = var.compartment_ocid
  display_name   = "secrets-rotation"
  subnet_ids     = [var.subnet_id]
}

resource "oci_functions_function" "rotator" {
  application_id     = oci_functions_application.rotation.id
  display_name       = "secret-rotator"
  memory_in_mbs      = 128
  timeout_in_seconds = 60

  source_details {
    source_type = "CONTAINER_IMAGE"
    image       = var.image
  }
}

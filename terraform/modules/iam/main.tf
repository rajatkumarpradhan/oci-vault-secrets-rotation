resource "oci_identity_dynamic_group" "rotators" {
  compartment_id = var.tenancy_ocid
  name           = "secret-rotation-functions"
  description    = "Functions allowed to rotate vault secrets"
  matching_rule  = "ALL {resource.type = 'fnfunc', resource.compartment.id = '${var.compartment_ocid}'}"
}

resource "oci_identity_policy" "rotation" {
  compartment_id = var.tenancy_ocid
  name           = "secret-rotation-policy"
  description    = "Least-privilege grants for the rotation function"
  statements = [
    "allow dynamic-group secret-rotation-functions to manage secret-content in compartment id ${var.compartment_ocid}",
    "allow dynamic-group secret-rotation-functions to use keys in compartment id ${var.compartment_ocid}",
    "allow dynamic-group secret-rotation-functions to use metrics in compartment id ${var.compartment_ocid}",
  ]
}

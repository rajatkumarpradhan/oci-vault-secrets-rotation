resource "oci_core_vcn" "this" {
  compartment_id = var.compartment_ocid
  display_name   = "secrets-rotation-vcn"
  cidr_blocks    = ["10.50.0.0/16"]
  dns_label      = "rotvcn"
}

resource "oci_core_subnet" "private" {
  compartment_id             = var.compartment_ocid
  vcn_id                     = oci_core_vcn.this.id
  display_name               = "fn-subnet"
  cidr_block                 = "10.50.1.0/24"
  prohibit_public_ip_on_vnic = true
  dns_label                  = "fnsubnet"
}

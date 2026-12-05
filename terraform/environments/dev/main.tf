module "network" {
  source           = "../../modules/network"
  compartment_ocid = var.compartment_ocid
}

module "rotation_fn" {
  source           = "../../modules/rotation_fn"
  compartment_ocid = var.compartment_ocid
  subnet_id        = module.network.subnet_id
  image            = var.rotator_image
}

module "vault" {
  source               = "../../modules/vault"
  compartment_ocid     = var.compartment_ocid
  rotation_function_id = module.rotation_fn.function_id
}

module "iam" {
  source           = "../../modules/iam"
  compartment_ocid = var.compartment_ocid
  tenancy_ocid     = var.tenancy_ocid
}

module "monitoring" {
  source           = "../../modules/monitoring"
  compartment_ocid = var.compartment_ocid
  alarm_email      = var.alarm_email
  function_id      = module.rotation_fn.function_id
}

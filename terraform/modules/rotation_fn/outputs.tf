output "function_id" {
  value = oci_functions_function.rotator.id
}

output "test_surface" {
  value = {
    memory_mb   = oci_functions_function.rotator.memory_in_mbs
    timeout_s   = oci_functions_function.rotator.timeout_in_seconds
    source_type = one([for s in oci_functions_function.rotator.source_details : s.source_type])
  }
}

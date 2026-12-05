output "secret_id" {
  value = module.vault.secret_id
}

output "rotation_function_id" {
  value = module.rotation_fn.function_id
}

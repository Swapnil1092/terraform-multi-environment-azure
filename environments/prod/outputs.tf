output "resource_group_name" {
  description = "Name of the PROD Resource Group"
  value       = module.infrastructure.resource_group_name
}

output "resource_group_id" {
  description = "ID of the PROD Resource Group"
  value       = module.infrastructure.resource_group_id
}
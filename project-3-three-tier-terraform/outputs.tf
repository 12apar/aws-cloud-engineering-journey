output "vpc_id" {
  description = "ID of the VPC"
  value       = module.vpc.vpc_id
}

output "vpc_cidr_block" {
  description = "CIDR block of the VPC"
  value       = module.vpc.vpc_cidr_block
}
output "subnet_ids" {
  description = "Map of subnet names to subnet IDs"
  value       = module.subnets.subnet_ids
}
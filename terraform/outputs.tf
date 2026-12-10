output "vpc_id" {
  description = "ID cua VPC"
  value       = module.vpc.vpc_id
}

output "public_subnet_id" {
  description = "ID cua public subnet"
  value       = module.vpc.public_subnet_id
}

output "private_subnet_id" {
  description = "ID cua private subnet"
  value       = module.vpc.private_subnet_id
}

output "igw_id" {
  description = "ID cua Internet Gateway"
  value       = module.vpc.igw_id
}

output "default_sg_id" {
  description = "ID cua Default Security Group da bi go het rule"
  value       = module.vpc.default_sg_id
}

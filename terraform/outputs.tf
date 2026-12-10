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

output "nat_gateway_id" {
  description = "ID cua NAT Gateway"
  value       = module.nat_gateway.nat_gateway_id
}

output "nat_public_ip" {
  description = "IP public cua NAT Gateway"
  value       = module.nat_gateway.nat_public_ip
}

output "public_rt_id" {
  description = "ID cua public route table"
  value       = module.route_tables.public_rt_id
}

output "private_rt_id" {
  description = "ID cua private route table"
  value       = module.route_tables.private_rt_id
}

output "public_sg_id" {
  description = "ID cua Security Group cho bastion"
  value       = module.security_groups.public_sg_id
}

output "private_sg_id" {
  description = "ID cua Security Group cho may private"
  value       = module.security_groups.private_sg_id
}

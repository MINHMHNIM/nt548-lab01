data "aws_availability_zones" "kha_dung" {
  state = "available"
}

module "vpc" {
  source = "./modules/vpc"

  ten_du_an           = var.ten_du_an
  vpc_cidr            = var.vpc_cidr
  public_subnet_cidr  = var.public_subnet_cidr
  private_subnet_cidr = var.private_subnet_cidr
  az                  = data.aws_availability_zones.kha_dung.names[0]
}

module "nat_gateway" {
  source = "./modules/nat_gateway"

  ten_du_an        = var.ten_du_an
  public_subnet_id = module.vpc.public_subnet_id

  depends_on = [module.vpc]
}

module "route_tables" {
  source = "./modules/route_tables"

  ten_du_an         = var.ten_du_an
  vpc_id            = module.vpc.vpc_id
  igw_id            = module.vpc.igw_id
  nat_gateway_id    = module.nat_gateway.nat_gateway_id
  public_subnet_id  = module.vpc.public_subnet_id
  private_subnet_id = module.vpc.private_subnet_id
}

module "security_groups" {
  source = "./modules/security_groups"

  ten_du_an  = var.ten_du_an
  vpc_id     = module.vpc.vpc_id
  my_ip_cidr = var.my_ip_cidr
}

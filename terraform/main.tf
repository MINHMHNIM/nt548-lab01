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

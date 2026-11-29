module "ec2" {
  source = "./modules/ecs"

  region            = var.region
  availability_zone = var.availability_zone
  instance_type     = var.instance_type
  instance_ami      = var.instance_ami
}

module "vpc" {
  source = "./modules/vpc"

  availability_zone = var.availability_zone
  vpc_cidr          = var.vpc_cidr
  subnet_cidr       = var.subnet_cidr
  route_cidr        = var.route_cidr
}

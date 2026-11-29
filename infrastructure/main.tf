module "ec2" {
  source = "./modules/ecs"

  vpc_id    = module.vpc.vpc_id
  subnet_id = module.vpc.subnet_id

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

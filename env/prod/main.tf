module "vpc" {
  source          = "../../modules/vpc"
  vpc_cidr        = var.vpc_cidr
  public_subnets  = var.public_subnets
  private_subnets = var.private_subnets
}

module "security" {
  source         = "../../modules/security"
  vpc_id         = module.vpc.vpc_id
  whitelist_ips  = var.whitelist_ips
  app_port       = var.app_port
}

module "alb" {
  source             = "../../modules/alb"
  vpc_id             = module.vpc.vpc_id
  public_subnet_ids  = module.vpc.public_subnet_ids
  alb_sg_id          = module.security.alb_sg_id
  app_port           = var.app_port
  acm_cert_arn       = var.acm_cert_arn
}

module "compute" {
  source               = "../../modules/compute"
  ami_id               = var.ami_id
  instance_type        = var.instance_type
  app_sg_id            = module.security.app_sg_id
  private_subnet_ids   = module.vpc.private_subnet_ids
  target_group_arn    = module.alb.target_group_arn
}

module "mongodb" {
  source           = "../../modules/mongodb"
  atlas_project_id = var.atlas_project_id
}

module "vpc_endpoint" {
  source               = "../../modules/vpc-endpoint"
  vpc_id               = module.vpc.vpc_id
  private_subnet_ids   = module.vpc.private_subnet_ids
  mongodb_sg_id        = module.security.mongodb_sg_id
  atlas_service_name   = var.atlas_service_name
}

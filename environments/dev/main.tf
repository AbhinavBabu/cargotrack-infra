module "networking" {

  source = "../../modules/networking"

  project_name = var.project_name
  vpc_cidr     = var.vpc_cidr
}

module "security" {

  source = "../../modules/security"

  project_name = var.project_name

  vpc_id = module.networking.vpc_id
}

module "compute" {

  source = "../../modules/compute"

  project_name = var.project_name

  vpc_id = module.networking.vpc_id

  public_subnet_ids = module.networking.public_subnet_ids
  web_subnet_ids    = module.networking.web_subnet_ids
  app_subnet_ids    = module.networking.app_subnet_ids

  external_alb_sg_id = module.security.external_alb_sg_id
  frontend_sg_id     = module.security.frontend_sg_id
  internal_alb_sg_id = module.security.internal_alb_sg_id
  backend_sg_id      = module.security.backend_sg_id
}

module "database" {

  source = "../../modules/database"

  project_name = var.project_name

  db_subnet_ids = module.networking.db_subnet_ids

  database_sg_id = module.security.database_sg_id
}
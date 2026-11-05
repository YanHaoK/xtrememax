locals {
  prefix = "${var.name}-${var.environment}"
}

module "network" {
  source             = "../../../../modules/network"
  name               = local.prefix
  vpc_cidr           = var.vpc_cidr
  availability_zones = var.availability_zones
  single_nat_gateway = var.single_nat_gateway
}

module "security" {
  source = "../../../../modules/security"
  name   = local.prefix
  vpc_id = module.network.vpc_id
}

module "database" {
  source                      = "../../../../modules/database"
  name                        = local.prefix
  region                      = var.region
  data_subnet_ids             = module.network.data_subnet_ids
  app_subnet_ids              = module.network.app_subnet_ids
  db_security_group_id        = module.security.db_security_group_id
  bootstrap_security_group_id = module.security.bootstrap_security_group_id
  instance_class              = var.db_instance_class
  multi_az                    = var.db_multi_az
  deletion_protection         = var.deletion_protection
  bootstrap_zip_path          = var.bootstrap_zip_path
  # Lambda needs working NAT routes before invoking the initializer.
  depends_on = [module.network]
}

module "storage" {
  source            = "../../../../modules/storage"
  name              = local.prefix
  subnet_ids        = module.network.data_subnet_ids
  security_group_id = module.security.efs_security_group_id
}

module "edge" {
  source                = "../../../../modules/edge"
  setup_mode            = var.setup_mode
  name                  = local.prefix
  vpc_id                = module.network.vpc_id
  public_subnet_ids     = module.network.public_subnet_ids
  alb_security_group_id = module.security.alb_security_group_id
  origin_domain_name    = var.origin_domain_name
  hosted_zone_id        = var.hosted_zone_id
  deletion_protection   = var.deletion_protection
}

module "web" {
  source               = "../../../../modules/web"
  name                 = local.prefix
  region               = var.region
  ami_id               = var.ami_id
  wordpress_image      = var.wordpress_image
  instance_type        = var.instance_type
  subnet_ids           = module.network.app_subnet_ids
  security_group_id    = module.security.web_security_group_id
  target_group_arn     = module.edge.target_group_arn
  site_url             = module.edge.site_url
  desired_capacity     = var.desired_capacity
  app_secret_arn       = module.database.app_secret_arn
  efs_id               = module.storage.file_system_id
  efs_arn              = module.storage.file_system_arn
  efs_access_point_id  = module.storage.access_point_id
  efs_access_point_arn = module.storage.access_point_arn
  # Instances must not start before mount targets and application credentials exist.
  depends_on = [module.storage, module.database, module.network]
}

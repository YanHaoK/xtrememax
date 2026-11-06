module "storage" {
  source             = "../modules/efs"
  name               = local.prefix
  mount_targets      = { for key, subnet in local.data_subnets : key => subnet.id }
  security_group_ids = [module.security_groups["efs"].id]
  access_points      = { uploads = { path = "/wordpress/uploads", uid = 33, gid = 33, permissions = "0755" } }
  tags               = local.tags
}

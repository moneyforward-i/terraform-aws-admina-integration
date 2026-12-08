# AWS IAM integration (Read Only)
module "admina_iam_integration" {
  source  = "moneyforward-i/admina-integration/aws"
  version = "~> 2.0"

  integration_type = "iam"
  permission_scope = "read"
}

# AWS IAM Identity Center integration (Read and Write)
module "admina_identity_center_integration" {
  source  = "moneyforward-i/admina-integration/aws"
  version = "~> 2.0"

  integration_type = "identity_center"
  permission_scope = "full"
}

output "admina_iam_role_arn" {
  value = module.admina_iam_integration.role_arn
}

output "admina_iam_role_external_id" {
  value = module.admina_iam_integration.external_id
}

output "admina_identity_center_role_arn" {
  value = module.admina_identity_center_integration.role_arn
}

output "admina_identity_center_role_external_id" {
  value = module.admina_identity_center_integration.external_id
}

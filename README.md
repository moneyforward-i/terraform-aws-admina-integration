# terraform-aws-admina-integration

<!-- # Short Description -->

This is a Terraform Module that creates the IAM role that Admina (provided by Money Forward i) uses to integrate with AWS.

https://registry.terraform.io/modules/moneyforward-i/admina-integration/aws/latest


<!-- # Badges -->
[![Latest Rlease](https://badgen.net/github/release/moneyforward-i/terraform-aws-admina-integration?icon=github&color=cyan)](https://github.com/moneyforward-i/terraform-aws-admina-integration/releases/latest)
[![Terraform Regstly](https://badgen.net/badge/icon/available?icon=terraform&label=registry&color=cyan)](https://registry.terraform.io/modules/moneyforward-i/admina-integration/aws/latest)

[![Github issues](https://img.shields.io/github/issues/moneyforward-i/terraform-aws-admina-integration)](https://github.com/moneyforward-i/terraform-aws-admina-integration/issues)
[![Github forks](https://img.shields.io/github/forks/moneyforward-i/terraform-aws-admina-integration)](https://github.com/moneyforward-i/terraform-aws-admina-integration/network/members)
[![Github stars](https://img.shields.io/github/stars/moneyforward-i/terraform-aws-admina-integration)](https://github.com/moneyforward-i/terraform-aws-admina-integration/stargazers)
[![Github top language](https://img.shields.io/github/languages/top/moneyforward-i/terraform-aws-admina-integration)](https://github.com/moneyforward-i/terraform-aws-admina-integration/)
[![Github license](https://img.shields.io/github/license/moneyforward-i/terraform-aws-admina-integration)](https://github.com/moneyforward-i/terraform-aws-admina-integration/)

# Tags

`Admina` `SaaS Management Platform`

# Advantages

You can easily create a Role to connect Admina with AWS which was provided by Money Forward i.

This Terraform Module is maintained regularly by Money Forward i,
so you can easily keep it up-to-date by importing it as a Module.

[Official page(JP)](https://i.moneyforward.com/) [(EN)](https://i.moneyforward.com/us/)

Integration guides:
- [AWS IAM](https://support.i.moneyforward.com/integrations/dc2mjsw9oy-aws)
- [AWS IAM Identity Center](https://support.i.moneyforward.com/integrations/eujd10zuc3-aws-sso)

# Integrations and permissions

One module instance creates one role for one integration.
To use both the AWS IAM integration and the AWS IAM Identity Center integration, create two module instances.

| `integration_type` | Admina integration | Role name |
|---|---|---|
| `iam` | AWS IAM | `Admina-IAM-Integration-Role` |
| `identity_center` | AWS IAM Identity Center | `Admina-IdentityCenter-Integration-Role` |

Set `permission_scope` to the permission that you select on the Admina integration page.

| `permission_scope` | Admina permission | Granted actions |
|---|---|---|
| `read` | Read Only | Read actions only |
| `full` | Read and Write | Read actions and the actions to create and delete accounts |

## AWS IAM (`iam`)

| Scope | Actions |
|---|---|
| `read`, `full` | `account:GetContactInformation`, `iam:GetAccessKeyLastUsed`, `iam:GetRole`, `iam:ListAccessKeys`, `iam:ListAttachedUserPolicies`, `iam:ListMFADevices`, `iam:ListRolePolicies`, `iam:ListRoles`, `iam:ListUserPolicies`, `iam:ListUsers`, `iam:ListUserTags` |
| `full` only | `iam:CreateUser`, `iam:DeleteAccessKey`, `iam:DeleteLoginProfile`, `iam:DeleteRole`, `iam:DeleteUser`, `iam:DetachRolePolicy`, `iam:DetachUserPolicy`, `iam:ListAttachedRolePolicies`, `iam:TagUser` |

## AWS IAM Identity Center (`identity_center`)

| Scope | Actions |
|---|---|
| `read`, `full` | `identitystore:ListGroupMemberships`, `identitystore:ListGroups`, `identitystore:ListUsers`, `organizations:ListAccounts`, `sso:DescribePermissionSet`, `sso:ListAccountAssignmentsForPrincipal`, `sso:ListInstances`, `sso:ListPermissionSets` |
| `full` only | `identitystore:CreateGroupMembership`, `identitystore:CreateUser`, `identitystore:DeleteUser` |

## Custom permissions

This module supports only the two permission sets above.
If you need other permissions, we recommend creating the role in your own code instead of this module. It is simpler.
The integration guides above list the trust policy and the permissions for each Admina permission.

# Upgrading from v1

v2 is a breaking change.

- `integration_type` and `permission_scope` are required.
- The role is renamed from `IT-Management-Cloud-Integration-Role` to `Admina-IAM-Integration-Role` or `Admina-IdentityCenter-Integration-Role`. Terraform replaces the role, so the role ARN changes. Enter the new role ARN on the Admina integration page.
- The External ID does not change. If you rename the module block, add a `moved` block so that Terraform keeps the External ID:

```hcl
moved {
  from = module.itmc-integration
  to   = module.admina_iam_integration
}
```

# About Module
<!-- 
  The following Document is automatically generated. 
  If you want to change them, edit `./.terraform-docs.yml`. 
-->
<!-- BEGIN_TF_DOCS -->

<!-- Creates an IAM role that Admina assumes to integrate with AWS.
One module instance creates one role for either the AWS IAM integration or the AWS IAM Identity Center integration. -->

Some more information can go here.

## Installation
Just only add the following code to your Terraform code

```hcl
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
```
To learn how to use Modules in Terraform, let's to see [here](https://developer.hashicorp.com/terraform/language/modules).

## Specifications
### Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_integration_type"></a> [integration\_type](#input\_integration\_type) | The Admina integration that uses the role. Use 'iam' for AWS IAM or 'identity\_center' for AWS IAM Identity Center. Create one module instance per integration. | `string` | n/a | yes |
| <a name="input_permission_scope"></a> [permission\_scope](#input\_permission\_scope) | The permission that you select on the Admina integration page. Use 'read' for Read Only or 'full' for Read and Write (account creation and deletion). | `string` | n/a | yes |
| <a name="input_role_path"></a> [role\_path](#input\_role\_path) | Path to place the Role. | `string` | `"/integration/"` | no |
| <a name="input_additional_tags"></a> [additional\_tags](#input\_additional\_tags) | A mapping of additional resource tags | `map(string)` | `{}` | no |
<!-- ### Modules

No modules. -->
### Outputs

| Name | Description |
|------|-------------|
| <a name="output_role_arn"></a> [role\_arn](#output\_role\_arn) | The ARN of the created role. Enter it on the Admina integration page. |
| <a name="output_external_id"></a> [external\_id](#output\_external\_id) | The External ID of the created role. Enter it on the Admina integration page. |
<!--  -->
<!--  -->
### Resources

| Name | Type |
|------|------|
| [aws_iam_role.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role_policy.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy) | resource |
| [random_id.external_id](https://registry.terraform.io/providers/hashicorp/random/latest/docs/resources/id) | resource |
| [aws_iam_policy_document.role_policy](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.trusted_policy](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
<!--  -->
<!-- END_TF_DOCS -->


<!-- CREATED_BY_LEADYOU_README_GENERATOR -->
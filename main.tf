/**
 * Creates an IAM role that Admina assumes to integrate with AWS.
 * One module instance creates one role for either the AWS IAM integration or the AWS IAM Identity Center integration.
 */

locals {
  admina_account_id = "162001151631"
  is_full_scope     = var.permission_scope == "full"

  integrations = {
    iam = {
      role_name    = "Admina-IAM-Integration-Role"
      display_name = "AWS IAM"
      read_actions = [
        "account:GetContactInformation",
        "iam:GetAccessKeyLastUsed",
        "iam:GetRole",
        "iam:ListAccessKeys",
        "iam:ListAttachedUserPolicies",
        "iam:ListMFADevices",
        "iam:ListRolePolicies",
        "iam:ListRoles",
        "iam:ListUserPolicies",
        "iam:ListUsers",
        "iam:ListUserTags",
      ]
      write_actions = [
        "iam:CreateUser",
        "iam:DeleteAccessKey",
        "iam:DeleteLoginProfile",
        "iam:DeleteRole",
        "iam:DeleteUser",
        "iam:DetachRolePolicy",
        "iam:DetachUserPolicy",
        "iam:ListAttachedRolePolicies",
        "iam:TagUser",
      ]
    }
    identity_center = {
      role_name    = "Admina-IdentityCenter-Integration-Role"
      display_name = "AWS IAM Identity Center"
      read_actions = [
        "identitystore:ListGroupMemberships",
        "identitystore:ListGroups",
        "identitystore:ListUsers",
        "organizations:ListAccounts",
        "sso:DescribePermissionSet",
        "sso:ListAccountAssignmentsForPrincipal",
        "sso:ListInstances",
        "sso:ListPermissionSets",
      ]
      write_actions = [
        "identitystore:CreateGroupMembership",
        "identitystore:CreateUser",
        "identitystore:DeleteUser",
      ]
    }
  }

  integration = local.integrations[var.integration_type]
}

resource "random_id" "external_id" {
  byte_length = 32
}

moved {
  from = random_id.extrnal_id
  to   = random_id.external_id
}

resource "aws_iam_role" "this" {
  path               = var.role_path
  name               = local.integration.role_name
  description        = "Admina uses this role for the ${local.integration.display_name} integration."
  assume_role_policy = data.aws_iam_policy_document.trusted_policy.json
  tags = merge(
    var.additional_tags,
    {
      "Name" = replace(local.integration.role_name, "-", " ")
    },
  )
}

data "aws_iam_policy_document" "trusted_policy" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::${local.admina_account_id}:root"]
    }
    condition {
      test     = "StringEquals"
      variable = "sts:ExternalId"
      values   = [random_id.external_id.id]
    }
  }
}

resource "aws_iam_role_policy" "this" {
  name   = "${local.integration.role_name}-Policy"
  role   = aws_iam_role.this.id
  policy = data.aws_iam_policy_document.role_policy.json
}

data "aws_iam_policy_document" "role_policy" {
  statement {
    sid       = "AdminaReadAccess"
    effect    = "Allow"
    actions   = local.integration.read_actions
    resources = ["*"]
  }

  dynamic "statement" {
    for_each = local.is_full_scope ? [1] : []
    content {
      sid       = "AdminaWriteAccess"
      effect    = "Allow"
      actions   = local.integration.write_actions
      resources = ["*"]
    }
  }
}

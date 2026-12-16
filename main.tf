locals {
  extrnal_id     = random_id.extrnal_id.id
  integration_id = "162001151631"
  is_full_scope  = var.permission_scope == "full"

  # Principals allowed to assume the role. With no trusted_principal_arns, the whole
  # integration account is trusted (account root), which was the only behavior before.
  trusted_principal_arns = length(var.trusted_principal_arns) > 0 ? var.trusted_principal_arns : ["arn:aws:iam::${local.integration_id}:root"]
}

resource "random_id" "extrnal_id" {
  byte_length = 32
}

resource "aws_iam_role" "this" {
  path               = var.role_path
  name               = "Admina-Integration-Role"
  description        = "Admina uses this role to integrate with AWS."
  assume_role_policy = data.aws_iam_policy_document.trusted_policy.json
  tags = merge(
    var.additional_tags,
    {
      "Name" = "Admina Integration Role"
    },
  )
}

data "aws_iam_policy_document" "trusted_policy" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "AWS"
      identifiers = local.trusted_principal_arns
    }
    condition {
      test     = "StringEquals"
      variable = "sts:ExternalId"
      values   = [local.extrnal_id]
    }
  }
}

resource "aws_iam_role_policy" "role_policy" {
  name   = "Admina-Integration-Role-Policy"
  role   = aws_iam_role.this.id
  policy = data.aws_iam_policy_document.role_policy.json
}

data "aws_iam_policy_document" "role_policy" {
  statement {
    sid    = "IAMReadAccess"
    effect = "Allow"
    actions = [
      "iam:GetAccessKeyLastUsed",
      "iam:GetRole",
      "iam:ListAccessKeys",
      "iam:ListAttachedRolePolicies",
      "iam:ListAttachedUserPolicies",
      "iam:ListGroupsForUser",
      "iam:ListMFADevices",
      "iam:ListRolePolicies",
      "iam:ListRoles",
      "iam:ListUserPolicies",
      "iam:ListUsers",
      "iam:ListUserTags",
    ]
    resources = ["*"]
  }

  dynamic "statement" {
    for_each = local.is_full_scope ? [1] : []
    content {
      sid    = "IAMWriteAccess"
      effect = "Allow"
      actions = [
        "iam:CreateUser",
        "iam:DeleteAccessKey",
        "iam:DeleteLoginProfile",
        "iam:DeleteRole",
        "iam:DeleteUser",
        "iam:DetachRolePolicy",
        "iam:DetachUserPolicy",
        "iam:TagUser",
      ]
      resources = ["*"]
    }
  }

  statement {
    sid    = "AccountReadAccess"
    effect = "Allow"
    actions = [
      "account:GetContactInformation",
    ]
    resources = ["*"]
  }

  statement {
    sid    = "IdentityStoreReadAccess"
    effect = "Allow"
    actions = [
      "identitystore:ListGroups",
      "identitystore:ListGroupMemberships",
      "identitystore:ListUsers",
    ]
    resources = ["*"]
  }

  dynamic "statement" {
    for_each = local.is_full_scope ? [1] : []
    content {
      sid    = "IdentityStoreWriteAccess"
      effect = "Allow"
      actions = [
        "identitystore:CreateGroupMembership",
        "identitystore:CreateUser",
        "identitystore:DeleteGroupMembership",
        "identitystore:DeleteUser",
      ]
      resources = ["*"]
    }
  }

  statement {
    sid    = "SSOAdminReadAccess"
    effect = "Allow"
    actions = [
      "sso:DescribePermissionSet",
      "sso:ListAccountAssignments",
      "sso:ListAccountAssignmentsForPrincipal",
      "sso:ListInstances",
      "sso:ListPermissionSets",
    ]
    resources = ["*"]
  }

  dynamic "statement" {
    for_each = local.is_full_scope ? [1] : []
    content {
      sid    = "SSOAdminWriteAccess"
      effect = "Allow"
      actions = [
        "sso:DeleteAccountAssignment",
      ]
      resources = ["*"]
    }
  }

  statement {
    sid    = "OrganizationsReadAccess"
    effect = "Allow"
    actions = [
      "organizations:ListAccounts",
    ]
    resources = ["*"]
  }
}


variable "additional_tags" {
  type        = map(string)
  description = "A mapping of additional resource tags"
  default     = {}
}

variable "role_path" {
  type        = string
  default     = "/integration/"
  description = "Path to place the Role."
}

variable "permission_scope" {
  type        = string
  default     = "full"
  description = "Permission scope for the integration role. Use 'full' for read-write access (provisioning/deprovisioning enabled) or 'read' for read-only access."

  validation {
    condition     = contains(["full", "read"], var.permission_scope)
    error_message = "permission_scope must be either 'full' or 'read'."
  }
}

variable "trusted_principal_arns" {
  type        = list(string)
  default     = []
  description = "ARNs of the IAM roles or users in the integration account that may assume the role. Empty (the default) trusts the whole integration account (account root). The sts:ExternalId condition applies either way."

  validation {
    condition     = alltrue([for arn in var.trusted_principal_arns : can(regex("^arn:aws:iam::[0-9]{12}:(role|user)/", arn))])
    error_message = "Each trusted_principal_arns entry must be an IAM role or user ARN."
  }
}

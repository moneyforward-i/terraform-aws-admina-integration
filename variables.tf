variable "integration_type" {
  type        = string
  description = "The Admina integration that uses the role. Use 'iam' for AWS IAM or 'identity_center' for AWS IAM Identity Center. Create one module instance per integration."

  validation {
    condition     = contains(["iam", "identity_center"], var.integration_type)
    error_message = "integration_type must be either 'iam' or 'identity_center'."
  }
}

variable "permission_scope" {
  type        = string
  description = "The permission that you select on the Admina integration page. Use 'read' for Read Only or 'full' for Read and Write (account creation and deletion)."

  validation {
    condition     = contains(["read", "full"], var.permission_scope)
    error_message = "permission_scope must be either 'read' or 'full'."
  }
}

variable "role_path" {
  type        = string
  default     = "/integration/"
  description = "Path to place the Role."
}

variable "additional_tags" {
  type        = map(string)
  description = "A mapping of additional resource tags"
  default     = {}
}

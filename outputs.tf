output "role_arn" {
  value       = aws_iam_role.this.arn
  description = "The ARN of the created role. Enter it on the Admina integration page."
}

output "external_id" {
  value       = random_id.external_id.id
  description = "The External ID of the created role. Enter it on the Admina integration page."
}

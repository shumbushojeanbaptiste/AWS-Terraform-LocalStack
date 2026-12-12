
output "aws_region" {
  description = "AWS region used in the local lab"
  value       = var.aws_region
}

output "s3_bucket_name" {
  description = "Created S3 bucket"
  value       = aws_s3_bucket.parking_assets.bucket
}

output "s3_bucket_arn" {
  description = "S3 bucket ARN"
  value       = aws_s3_bucket.parking_assets.arn
}

# manaualy uploaded
output "uploaded_object_key" {
  description = "S3 object uploaded by Terraform"
  value       = aws_s3_object.terraform_document.key
}

# IAM management
output "iam_user_name" {
  value = aws_iam_user.parking_app.name
}

output "iam_policy_arn" {
  value = aws_iam_policy.parking_s3_access.arn
}

output "app_access_key_id" {
  value = aws_iam_access_key.parking_app.id
}

output "app_secret_access_key" {
  value     = aws_iam_access_key.parking_app.secret
  sensitive = true
}

# vpc managemnent
output "vpc_id" {
  value = aws_vpc.parking.id
}

output "vpc_cidr" {
  value = aws_vpc.parking.cidr_block
}

output "public_subnet_id" {
  value = aws_subnet.public.id
}

output "private_subnet_id" {
  value = aws_subnet.private.id
}

output "internet_gateway_id" {
  value = aws_internet_gateway.parking.id
}

# security group mmanagement

output "public_security_group_id" {
  value = aws_security_group.public.id
}

output "application_security_group_id" {
  value = aws_security_group.application.id
}

output "database_security_group_id" {
  value = aws_security_group.database.id
}
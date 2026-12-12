
variable "aws_region" {
  description = "AWS region for the local lab"
  type        = string
  default     = "us-east-1"
}

variable "bucket_name" {
  description = "Parking application S3 bucket"
  type        = string
}


resource "aws_s3_bucket" "parking_assets" {
  bucket = var.bucket_name

  tags = {
    Name        = "Parking Application Assets"
    Environment = "development"
    ManagedBy   = "Terraform"
    Project     = "Parking Management"
  }
}

resource "aws_s3_object" "terraform_document" {
  bucket = aws_s3_bucket.parking_assets.id
  key    = "terraform-upload.txt"
  source = "${path.module}/terraform-upload.txt"

  etag = filemd5("${path.module}/terraform-upload.txt")
}

# Dedicated application IAM user
resource "aws_iam_user" "parking_app" {
  name = "parking-app-local-user"

  tags = {
    Project     = "Parking Management"
    Environment = "development"
    ManagedBy   = "Terraform"
  }
}

# Allow access only to our Parking S3 bucket
resource "aws_iam_policy" "parking_s3_access" {
  name        = "parking-app-s3-access"
  description = "Allow listing and uploading/downloading Parking S3 objects"

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"

        Action = [
          "s3:ListBucket"
        ]

        Resource = aws_s3_bucket.parking_assets.arn
      },
      {
        Effect = "Allow"

        Action = [
          "s3:GetObject",
          "s3:PutObject"
        ]

        Resource = "${aws_s3_bucket.parking_assets.arn}/*"
      }
    ]
  })
}

# Attach the restricted policy to the user
resource "aws_iam_user_policy_attachment" "parking_app_s3" {
  user       = aws_iam_user.parking_app.name
  policy_arn = aws_iam_policy.parking_s3_access.arn
}

# Generate application access credentials
resource "aws_iam_access_key" "parking_app" {
  user = aws_iam_user.parking_app.name
}

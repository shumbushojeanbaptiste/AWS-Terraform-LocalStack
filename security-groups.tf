
# Security Group 1: Public entry point
resource "aws_security_group" "public" {
  name        = "parking-public-sg"
  description = "Allow public HTTP and HTTPS traffic"
  vpc_id      = aws_vpc.parking.id

  ingress {
    description = "Allow HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "Allow HTTPS"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "parking-public-sg"
    Tier = "public"
  }
}

# Security Group 2: Application tier
resource "aws_security_group" "application" {
  name        = "parking-application-sg"
  description = "Allow application traffic from public tier"
  vpc_id      = aws_vpc.parking.id

  ingress {
    description     = "Allow application traffic from public tier"
    from_port       = 8000
    to_port         = 8000
    protocol        = "tcp"
    security_groups = [aws_security_group.public.id]
  }

  tags = {
    Name = "parking-application-sg"
    Tier = "application"
  }
}

# Security Group 3: Database tier
resource "aws_security_group" "database" {
  name        = "parking-database-sg"
  description = "Allow PostgreSQL only from application tier"
  vpc_id      = aws_vpc.parking.id

  ingress {
    description     = "Allow PostgreSQL from application tier"
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [aws_security_group.application.id]
  }

  tags = {
    Name = "parking-database-sg"
    Tier = "database"
  }
}

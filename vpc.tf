
# Main Parking VPC
resource "aws_vpc" "parking" {
  cidr_block           = "10.20.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name        = "parking-vpc"
    Environment = "development"
    Project     = "Parking Management"
    ManagedBy   = "Terraform"
  }
}

# Public subnet
resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.parking.id
  cidr_block              = "10.20.1.0/24"
  availability_zone       = "${var.aws_region}a"
  map_public_ip_on_launch = true

  tags = {
    Name = "parking-public-subnet"
    Tier = "public"
  }
}

# Private subnet
resource "aws_subnet" "private" {
  vpc_id            = aws_vpc.parking.id
  cidr_block        = "10.20.2.0/24"
  availability_zone = "${var.aws_region}a"

  tags = {
    Name = "parking-private-subnet"
    Tier = "private"
  }
}

# Internet Gateway
resource "aws_internet_gateway" "parking" {
  vpc_id = aws_vpc.parking.id

  tags = {
    Name = "parking-internet-gateway"
  }
}

# Public route table
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.parking.id

  tags = {
    Name = "parking-public-route-table"
  }
}

# Default internet route for public subnet
resource "aws_route" "public_internet" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.parking.id
}

# Associate public subnet with public route table
resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

# Separate private route table
resource "aws_route_table" "private" {
  vpc_id = aws_vpc.parking.id

  tags = {
    Name = "parking-private-route-table"
  }
}

# Associate private subnet with private route table
resource "aws_route_table_association" "private" {
  subnet_id      = aws_subnet.private.id
  route_table_id = aws_route_table.private.id
}

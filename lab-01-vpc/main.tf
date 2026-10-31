
data "aws_availability_zones" "az" {
  state = "available"
}

locals {
  az_a = data.aws_availability_zones.az.names[0]
  az_b = data.aws_availability_zones.az.names[1]
}

resource "aws_vpc" "vpc_novatech" {
  cidr_block           = "10.10.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support   = true
  tags = {
    Name = "novatech-lab-vpc"
  }
}

resource "aws_internet_gateway" "igw_novatech" {
  vpc_id = aws_vpc.vpc_novatech.id

  tags = {
    Name = "novatech-lab-igw"
  }
}


resource "aws_route_table" "rtb_vpc_novatech" {
  vpc_id = aws_vpc.vpc_novatech.id

  tags = {
    Name = "novatech-public-rtb"
  }
}

resource "aws_route" "public_default" {
  route_table_id         = aws_route_table.rtb_vpc_novatech.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.igw_novatech.id
}


resource "aws_subnet" "public_novatech_subnet1" {
  vpc_id                  = aws_vpc.vpc_novatech.id
  cidr_block              = "10.10.1.0/24"
  availability_zone       = local.az_a
  map_public_ip_on_launch = true
  tags = {
    Name = "novatech-public-subnet-a"
  }
}

resource "aws_subnet" "public_novatech_subnet2" {
  vpc_id                  = aws_vpc.vpc_novatech.id
  cidr_block              = "10.10.2.0/24"
  availability_zone       = local.az_b
  map_public_ip_on_launch = true
  tags = {
    Name = "novatech-public-subnet-b"
  }
}

resource "aws_route_table_association" "rtb_association_public_novatech_subnet1" {
  subnet_id      = aws_subnet.public_novatech_subnet1.id
  route_table_id = aws_route_table.rtb_vpc_novatech.id
}

resource "aws_route_table_association" "rtb_association_public_novatech_subnet2" {
  subnet_id      = aws_subnet.public_novatech_subnet2.id
  route_table_id = aws_route_table.rtb_vpc_novatech.id
}
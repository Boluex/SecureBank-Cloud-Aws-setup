resource "aws_vpc" "securebank_vpc" {
  cidr_block = var.vpc_cidr
  tags = {
    Name = "${var.project_name}-vpc"
  }
}



resource "aws_internet_gateway" "securebank_igw" {
  vpc_id = aws_vpc.securebank_vpc.id
  tags = {
    Name = "${var.project_name}-igw"
  }
}


resource "aws_subnet" "securebank_public_subnet" {
  vpc_id            = aws_vpc.securebank_vpc.id
  cidr_block        = var.public_subnet_cidr
  availability_zone = var.availability_zone
  tags = {
    Name = "${var.project_name}-public-subnet"
  }
}


resource "aws_subnet" "securebank_private_subnet_1" {
  vpc_id            = aws_vpc.securebank_vpc.id
  cidr_block        = var.private_subnet_cidr_1
  availability_zone = var.availability_zone
  tags = {
    Name = "${var.project_name}-private-subnet-1"
  }
}


resource "aws_subnet" "securebank_private_subnet_2" {
  vpc_id            = aws_vpc.securebank_vpc.id
  cidr_block        = var.private_subnet_cidr_2
  availability_zone = var.availability_zone
  tags = {
    Name = "${var.project_name}-private-subnet-2"
  }
}



resource "aws_route_table" "securebank_public_route_table" {
  vpc_id = aws_vpc.securebank_vpc.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.securebank_igw.id
  }
  tags = {
    Name = "${var.project_name}-public-route-table"
  }
}


resource "aws_route_table_association" "securebank_public_subnet_route_table_association" {
  subnet_id      = aws_subnet.securebank_public_subnet.id
  route_table_id = aws_route_table.securebank_public_route_table.id
}


resource "aws_eip" "securebank_web_nat_eip" {
  domain = "vpc"
  tags = {
    Name = "${var.project_name}-web-nat-eip"
  }
}


resource "aws_nat_gateway" "securebank_web_nat_gateway" {
  allocation_id = aws_eip.securebank_web_nat_eip.id
  subnet_id     = aws_subnet.securebank_public_subnet.id
  tags = {
    Name = "${var.project_name}-web-nat-gateway"
  }
  depends_on = [aws_internet_gateway.securebank_igw]
}



resource "aws_route_table" "securebank_private_route_table_1" {
  vpc_id = aws_vpc.securebank_vpc.id
  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.securebank_web_nat_gateway.id
  }
  tags = {
    Name = "${var.project_name}-private-route-table-1"
  }
}


resource "aws_route_table_association" "securebank_private_subnet_route_table_association_1" {
  subnet_id      = aws_subnet.securebank_private_subnet_1.id
  route_table_id = aws_route_table.securebank_private_route_table_1.id
}


resource "aws_route_table" "securebank_private_route_table_2" {
  vpc_id = aws_vpc.securebank_vpc.id
  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.securebank_web_nat_gateway.id
  }
  tags = {
    Name = "${var.project_name}-private-route-table-2"
  }
}


resource "aws_route_table_association" "securebank_private_subnet_route_table_association_2" {
  subnet_id      = aws_subnet.securebank_private_subnet_2.id
  route_table_id = aws_route_table.securebank_private_route_table_2.id
}



resource "aws_security_group" "securebank_web_security_group_frontend" {
  name        = "${var.project_name}-web-security-group-frontend"
  description = "Security group for web servers"
  vpc_id      = aws_vpc.securebank_vpc.id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["${var.my_ip}"]
  }


  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = {
    Name = "${var.project_name}-web-security-group-frontend"
  }
}




resource "aws_security_group" "securebank_web_security_group_backend" {
  name        = "${var.project_name}-web-security-group-backend"
  description = "Security group for web servers"
  vpc_id      = aws_vpc.securebank_vpc.id

  ingress {
    from_port       = 8000
    to_port         = 8000
    protocol        = "tcp"
    security_groups = ["${aws_security_group.securebank_web_security_group_frontend.id}"]
  }

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["${var.my_ip}"]
  }


  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = {
    Name = "${var.project_name}-web-security-group-backend"
  }
}


resource "aws_security_group" "securebank_db_security_group" {
  name        = "${var.project_name}-db-security-group"
  description = "Security group for database"
  vpc_id      = aws_vpc.securebank_vpc.id

  ingress {
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = ["${aws_security_group.securebank_web_security_group_backend.id}"]
  }

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["${var.my_ip}"]
  }


  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["${var.vpc_cidr}"]
  }
  tags = {
    Name = "${var.project_name}-db-security-group"
  }
}

resource "aws_instance" "securebank_web_server_frontend" {
  ami                    = var.ami_id
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.securebank_public_subnet.id
  vpc_security_group_ids = [aws_security_group.securebank_web_security_group_frontend.id]
  tags = {
    Name = "${var.project_name}-web-server-frontend"
  }
}

resource "aws_instance" "securebank_web_server_backend" {
  ami                    = var.ami_id
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.securebank_private_subnet_1.id
  vpc_security_group_ids = [aws_security_group.securebank_web_security_group_backend.id]
  tags = {
    Name = "${var.project_name}-web-server-backend"
  }
}


resource "aws_instance" "securebank_db_server" {
  ami                    = var.ami_id
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.securebank_private_subnet_2.id
  vpc_security_group_ids = [aws_security_group.securebank_db_security_group.id]
  tags = {
    Name = "${var.project_name}-db-server"
  }
}
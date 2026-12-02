#VPC create
resource "aws_vpc" "login_vpc" {
  cidr_block       = var.vpc_cidr
  instance_tenancy = var.vpc_tenancy

  tags = {
    Name = var.vpc_name
  }
}

#Public Subnet
resource "aws_subnet" "login_pub_sub" {
  vpc_id     = aws_vpc.login_vpc.id
  for_each = var.public_cidr_sub
  cidr_block = each.value
  map_public_ip_on_launch = "true"

  tags = {
    Name = "${var.vpc_name}-${each.key}-subnet"
  }
}

#Private Subnet
resource "aws_subnet" "login_prv_sub" {
  vpc_id     = aws_vpc.login_vpc.id
  for_each = var.private_cidr_sub
  cidr_block = each.value
  map_public_ip_on_launch = "false"

  tags = {
    Name = "${var.vpc_name}-${each.key}-subnet"
  }
}

#Internet Gateway
resource "aws_internet_gateway" "internet_gateway" {
  vpc_id = aws_vpc.login_vpc.id

  tags = {
    Name = "${var.vpc_name}-Internet Gateway"
  }
}

#Public Route Table
resource "aws_route_table" "Public_route" {
  vpc_id = aws_vpc.login_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.internet_gateway.id
  }
  tags = {
    Name = "${var.vpc_name}-public-rt"
  }
}

#Public Subndet Assciation
resource "aws_route_table_association" "public_rt_assoc" {
    for_each = var.public_cidr_sub
    subnet_id      = aws_subnet.login_pub_sub[each.key].id
    route_table_id = aws_route_table.Public_route.id
}


#Private Route Table
resource "aws_route_table" "Private_route" {
  vpc_id = aws_vpc.login_vpc.id
  tags = {
    Name = "${var.vpc_name}-private-rt"
  }
}

#Private Subndet Assciation
resource "aws_route_table_association" "private_rt_assoc" {
    for_each = var.private_cidr_sub
    subnet_id      = aws_subnet.login_prv_sub[each.key].id
    route_table_id = aws_route_table.Private_route.id
}

#Public NACL
resource "aws_network_acl" "public_nacl" {
  vpc_id = aws_vpc.login_vpc.id

  egress {
    protocol   = "tcp"
    rule_no    = 200
    action     = "allow"
    cidr_block = "0.0.0.0/0"
    from_port  = 0
    to_port    = 65535
  }

  ingress {
    protocol   = "tcp"
    rule_no    = 100
    action     = "allow"
    cidr_block = "0.0.0.0/0"
    from_port  = 0
    to_port    = 65535
  }

  tags = {
    Name = "${var.vpc_name}-public_nacl"
  }
}

#Public NACL asscoiation
resource "aws_network_acl_association" "public_nacl_assoc" {
    for_each     = var.public_cidr_sub
    network_acl_id = aws_network_acl.public_nacl.id
    subnet_id      = aws_subnet.login_pub_sub[each.key].id
}

#Private NACL 
resource "aws_network_acl" "private_nacl" {
  vpc_id = aws_vpc.login_vpc.id

  egress {
    protocol   = "tcp"
    rule_no    = 200
    action     = "allow"
    cidr_block = "0.0.0.0/0"
    from_port  = 0
    to_port    = 65535
  }

  ingress {
    protocol   = "tcp"
    rule_no    = 100
    action     = "allow"
    cidr_block = "0.0.0.0/0"
    from_port  = 0
    to_port    = 65535
  }

  tags = {
    Name = "${var.vpc_name}-private_nacl"
  }
}


#Private NACL asscoiation
resource "aws_network_acl_association" "private_nacl_assoc" {
     for_each       = var.private_cidr_sub
     network_acl_id = aws_network_acl.private_nacl.id
     subnet_id      = aws_subnet.login_prv_sub[each.key].id
}

#Frontend sg
resource "aws_security_group" "frontend_sg" {
  name        = "login_frontend"
  description = "Allow Frontend Traffic"
  vpc_id      = aws_vpc.login_vpc.id

  tags = {
    Name = "${var.vpc_name}-frontend_sub_sg"
  }
}


#Frontend sg association
resource "aws_vpc_security_group_ingress_rule" "frontend_sg_assoc" {
    security_group_id = aws_security_group.frontend_sg.id
    count = length(var.login_fe_inbound_ports)
    cidr_ipv4         = var.login_fe_inbound_ports[count.index].cidr
    from_port         = var.login_fe_inbound_ports[count.index].port
    ip_protocol       = "tcp"
    to_port           = var.login_fe_inbound_ports[count.index].port
}

#Backend sg
resource "aws_security_group" "backend_sg" {
  name        = "login_backend"
  description = "Allow Backend Traffic"
  vpc_id      = aws_vpc.login_vpc.id

  tags = {
    Name = "${var.vpc_name}-backend_sub_sg"
  }
}

#Backend API sg association
resource "aws_vpc_security_group_ingress_rule" "backend_sg_assoc" {
    security_group_id = aws_security_group.backend_sg.id
    count = length(var.login_api_inbound_ports)
    cidr_ipv4         = var.login_api_inbound_ports[count.index].cidr
    from_port         = var.login_api_inbound_ports[count.index].port
    ip_protocol       = "tcp"
    to_port           = var.login_api_inbound_ports[count.index].port
}

#DB sg
resource "aws_security_group" "DB_sg" {
  name        = "login_dd"
  description = "Allow Postgres Traffic"
  vpc_id      = aws_vpc.login_vpc.id

  tags = {
    Name = "${var.vpc_name}-db_sub_sg"
  }
}

resource "aws_vpc_security_group_ingress_rule" "db_sg_assoc" {
    security_group_id = aws_security_group.DB_sg.id
    count = length(var.login_db_inbound_ports)
    cidr_ipv4         = var.login_db_inbound_ports[count.index].cidr
    from_port         = var.login_db_inbound_ports[count.index].port
    ip_protocol       = "tcp"
    to_port           = var.login_db_inbound_ports[count.index].port
}

# Locals for easier access of egress rules
locals {
  security_groups = {
    fe = aws_security_group.frontend_sg.id
    api = aws_security_group.backend_sg.id
    db = aws_security_group.DB_sg.id
  }
}

# Common Egress Rules - Outbound All
resource "aws_vpc_security_group_egress_rule" "login-common-outbound" {
  for_each          = local.security_groups
  security_group_id = each.value
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 0
  ip_protocol       = "tcp"
  to_port           = 65535
}

#Variable

#AWS Access Key
variable aws_access_key {
    description = "Please Input AWS Access Key ID"
}

# AWS Secret Key
variable aws_secret_key {
    description = "Please Input AWS Secret Key ID"
}

# Vpc Cidr
variable vpc_cidr {
    description = "please Input VPC CIDR"
}

#vpc tenancy
variable vpc_tenancy {
    description = "please Input VPC Tenancy"
}

#vpc name
variable vpc_name {
  description = "please Input VPC Name"
}

#Public Subnets
variable public_cidr_sub {
  description = "Please Input Subnet details"
  type = map(string)
  default = {
    frontend = "10.0.0.0/24"
    backend  = "10.0.1.0/24"
    loadbalancer = "10.0.2.0/24"
  }
}

#Private Subnets
variable private_cidr_sub {
  description = "Please Input Subnet details"
  type = map(string)
  default = {
    database = "10.0.3.0/24"
    cache    = "10.0.4.0/24"
  }
}

#Variable for Security Group frontend
variable "login_fe_inbound_ports" {
  type = list(object({
    port = number 
    cidr = string
  }))
  default = [ {
    port = 22,cidr = "0.0.0.0/0"},
    {port = 80,cidr = "0.0.0.0/0"},
   ]
}

#Variable for Security Group backend
variable "login_api_inbound_ports" {
  type = list(object({
    port = number 
    cidr = string
  }))
  default = [ {
    port = 22,cidr = "0.0.0.0/0"},
    {port = 80,cidr = "0.0.0.0/0"},
   ]
}

#Variable for Security Group database
variable "login_db_inbound_ports" {
  type = list(object({
    port = number
    cidr = string
  }))
  default = [ {
    port = 22,cidr = "0.0.0.0/0"},
    {port = 5432,cidr = "0.0.0.0/0"}
   ]
}

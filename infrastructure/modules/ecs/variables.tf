variable "region" {
  type    = string
  default = "eu-west-2a"
}

variable "availability_zone" {
  type    = string
  default = "eu-west-2a"
}

variable "instance_type" {
  type    = string
  default = "t3.micro"
}

variable "instance_ami" {
  type    = string
  default = "ami-0f34a23ccc1ac13d3"
}

variable "vpc_id" {
  type    = string
  default = aws_vpc.tf_vpc.id
}

variable "subnet_id" {
  type    = string
  default = aws_subnet.Public_Subnet.id
}


variable "availability_zone" {
  type    = string
  default = "eu-west-2a"
}

variable "vpc_cidr" {
  description = "CIDR for the vpc"
  type        = string
  default     = "10.0.0.0/16"
}

variable "subnet_cidr" {
  description = "CIDR for the subnet"
  type        = string
  default     = "10.0.0.0/24"
}

variable "route_cidr" {
  description = "CIDR for the route table"
  type        = string
  default     = "0.0.0.0/0"
}

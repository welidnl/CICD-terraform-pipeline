output "vpc_id" {
  value = aws_vpc.tf_vpc.id
}

output "subnet_id" {
  value = aws_subnet.Public_Subnet.id
}

output "EC2_ID" {
  description = "The ID of the EC2 Instance"
  value       = aws_instance.ec2_tf.id
}

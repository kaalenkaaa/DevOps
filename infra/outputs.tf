# output "public_ip" {
#   value = aws_instance.assignment_instance.public_ip
# }
#
# output "public_dns" {
#   value = aws_instance.assignment_instance.public_dns
# }
#
# output "frontend_url_80" {
#   value = "http://${aws_instance.assignment_instance.public_ip}"
# }
#
# output "frontend_url_8080" {
#   value = "http://${aws_instance.assignment_instance.public_ip}:8080"
# }
#
# output "backend_url" {
#   value = "http://${aws_instance.assignment_instance.public_ip}:8000/api/goals"
# }
#
# output "ssh_command" {
#   value = "ssh ubuntu@${aws_instance.assignment_instance.public_ip}"
# }

output "frontend_bucket_name" {
  value = aws_s3_bucket.frontend_bucket.bucket
}

output "frontend_website_url" {
  value = "http://${aws_s3_bucket.frontend_bucket.bucket}.s3-website-${var.aws_region}.amazonaws.com"
}

output "backend_url" {
  value = "http://${aws_lb.backend.dns_name}/api/goals"
}

output "alb_dns" {
  value = aws_lb.backend.dns_name
}

output "deploy_public_ip" {
  value = aws_instance.deploy.public_ip
}
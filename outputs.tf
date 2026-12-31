output "instance_id" {
  value = aws_instance.web.id
}

output "website_url" {
  value = "http://${aws_instance.web.public_ip}"
}

output "dashboard_url" {
  value = "https://${var.region}.console.aws.amazon.com/cloudwatch/home?region=${var.region}#dashboards/dashboard/${aws_cloudwatch_dashboard.main.dashboard_name}"
}
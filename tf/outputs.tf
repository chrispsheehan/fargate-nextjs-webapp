output "service-url" {
  value = "http://${aws_lb.lb.dns_name}:${var.load_balancer_port}"
}

output "repository_url" {
  description = "Amazon ECR repository URI for the portfolio image."
  value       = aws_ecr_repository.portfolio.repository_url
}

output "alb_dns_name" {
  description = "Application Load Balancer DNS name."
  value       = aws_lb.this.dns_name
}

output "service_name" {
  description = "ECS service name."
  value       = aws_ecs_service.this.name
}

output "cluster_name" {
  description = "ECS cluster name."
  value       = aws_ecs_cluster.this.name
}

output "domain_record" {
  description = "Route53 record created for the site."
  value       = aws_route53_record.site.fqdn
}

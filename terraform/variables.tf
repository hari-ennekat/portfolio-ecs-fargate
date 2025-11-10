variable "aws_region" {
  description = "AWS region for all resources."
  type        = string
  default     = "us-east-1"
}

variable "environment" {
  description = "Deployment environment identifier (e.g., dev, prod)."
  type        = string
  default     = "dev"
}

variable "domain_name" {
  description = "Fully qualified domain name to point at the ALB (e.g., site.example.com)."
  type        = string
}

variable "hosted_zone_id" {
  description = "Route53 hosted zone ID that contains the domain."
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC."
  type        = string
  default     = "10.0.0.0/16"
}

variable "container_port" {
  description = "Port exposed by the Nginx container."
  type        = number
  default     = 8080
}

variable "desired_count" {
  description = "Number of desired ECS tasks."
  type        = number
  default     = 2
}

variable "task_cpu" {
  description = "Fargate task CPU units."
  type        = number
  default     = 512
}

variable "task_memory" {
  description = "Fargate task memory (MiB)."
  type        = number
  default     = 1024
}

variable "image_tag" {
  description = "Container image tag to deploy from the ECR repository."
  type        = string
  default     = "latest"
}

variable "health_check_path" {
  description = "Path for the ALB target group health check."
  type        = string
  default     = "/"
}

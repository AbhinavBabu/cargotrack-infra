variable "project_name" {
  description = "Project name"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID"
  type        = string
}

variable "public_subnet_ids" {
  description = "Public subnet IDs"
  type        = list(string)
}

variable "web_subnet_ids" {
  description = "Web subnet IDs"
  type        = list(string)
}

variable "app_subnet_ids" {
  description = "App subnet IDs"
  type        = list(string)
}

variable "external_alb_sg_id" {
  description = "External ALB security group"
  type        = string
}

variable "frontend_sg_id" {
  description = "Frontend security group"
  type        = string
}

variable "internal_alb_sg_id" {
  description = "Internal ALB security group"
  type        = string
}

variable "backend_sg_id" {
  description = "Backend security group"
  type        = string
}
variable "project_name" {
  description = "Project label applied to every resource, used for safe cleanup"
  type        = string
  default     = "terraform-linux-fleet-guardian"
}

variable "app_node_count" {
  description = "Number of private app nodes"
  type        = number
  default     = 2

  validation {
    condition     = var.app_node_count >= 1 && var.app_node_count <= 5
    error_message = "app_node_count must be between 1 and 5."
  }
}

variable "lb_port" {
  description = "Host port (127.0.0.1) for the load balancer"
  type        = number
  default     = 8080
}

variable "bastion_port" {
  description = "Host port (127.0.0.1) for bastion SSH"
  type        = number
  default     = 2222
}

variable "enable_monitoring" {
  description = "Deploy Prometheus, Grafana and cAdvisor"
  type        = bool
  default     = false
}

variable "prometheus_port" {
  description = "Host port (127.0.0.1) for Prometheus"
  type        = number
  default     = 9090
}

variable "grafana_port" {
  description = "Host port (127.0.0.1) for Grafana"
  type        = number
  default     = 3000
}

output "public_network" {
  value = docker_network.public.name
}

output "private_network" {
  value = docker_network.private.name
}

output "base_image" {
  value = docker_image.base.name
}

output "ssh_private_key_path" {
  value = local_file.private_key.filename
}

output "lb_url" {
  value = "http://127.0.0.1:${var.lb_port}"
}

output "app_nodes" {
  value = docker_container.app[*].name
}

output "ssh_bastion_cmd" {
  value = "ssh -F infra/.keys/${local.prefix}_ssh_config fleet-bastion"
}

output "ssh_node_cmd" {
  value = "ssh -F infra/.keys/${local.prefix}_ssh_config ${local.prefix}-app-1"
}

output "prometheus_url" {
  value = var.enable_monitoring ? "http://127.0.0.1:${var.prometheus_port}" : null
}

output "grafana_url" {
  value = var.enable_monitoring ? "http://127.0.0.1:${var.grafana_port}" : null
}

output "grafana_password" {
  value     = var.enable_monitoring ? random_password.grafana[0].result : null
  sensitive = true
}

resource "docker_volume" "app_data" {
  count = var.app_node_count
  name  = "${local.prefix}-app-${count.index + 1}-data"

  dynamic "labels" {
    for_each = local.labels
    content {
      label = labels.key
      value = labels.value
    }
  }
}

resource "docker_container" "app" {
  count         = var.app_node_count
  name          = "${local.prefix}-app-${count.index + 1}"
  hostname      = "app-${count.index + 1}"
  image         = docker_image.base.image_id
  restart       = "unless-stopped"
  must_run      = true
  init          = true
  memory        = 128
  memory_swap   = 128
  security_opts = ["no-new-privileges:true"]

  env = [
    "NODE_ROLE=app",
    "AUTHORIZED_KEY=${trimspace(tls_private_key.fleet.public_key_openssh)}",
  ]

  capabilities {
    drop = ["ALL"]
    add  = local.node_caps
  }

  healthcheck {
    test         = ["CMD", "curl", "-fsS", "http://localhost/health"]
    interval     = "10s"
    timeout      = "3s"
    retries      = 3
    start_period = "5s"
  }

  volumes {
    volume_name    = docker_volume.app_data[count.index].name
    container_path = "/var/www/html"
  }

  # private network only: no published ports
  networks_advanced {
    name    = docker_network.private.name
    aliases = ["app-pool"]
  }

  dynamic "labels" {
    for_each = local.labels
    content {
      label = labels.key
      value = labels.value
    }
  }
}

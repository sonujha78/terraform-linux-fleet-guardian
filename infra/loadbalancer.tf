resource "docker_container" "lb" {
  name          = "${local.prefix}-lb"
  hostname      = "lb"
  image         = docker_image.base.image_id
  restart       = "unless-stopped"
  must_run      = true
  init          = true
  memory        = 128
  security_opts = ["no-new-privileges:true"]

  env = [
    "NODE_ROLE=lb",
    "AUTHORIZED_KEY=${trimspace(tls_private_key.fleet.public_key_openssh)}",
  ]

  capabilities {
    drop = ["ALL"]
    add  = local.node_caps
  }

  # nginx config is rendered from the list of app nodes
  upload {
    file = "/etc/nginx/sites-available/default"
    content = templatefile("${path.module}/templates/nginx-lb.conf.tftpl", {
      nodes = docker_container.app[*].name
    })
  }

  healthcheck {
    test         = ["CMD", "curl", "-fsS", "http://localhost/health"]
    interval     = "10s"
    timeout      = "3s"
    retries      = 3
    start_period = "5s"
  }

  ports {
    internal = 80
    external = var.lb_port
    ip       = "127.0.0.1"
  }

  networks_advanced {
    name = docker_network.public.name
  }

  networks_advanced {
    name = docker_network.private.name
  }

  dynamic "labels" {
    for_each = local.labels
    content {
      label = labels.key
      value = labels.value
    }
  }
}

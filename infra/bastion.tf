resource "docker_container" "bastion" {
  name          = "${local.prefix}-bastion"
  hostname      = "bastion"
  image         = docker_image.base.image_id
  restart       = "unless-stopped"
  must_run      = true
  init          = true
  memory        = 128
  memory_swap   = 128
  security_opts = ["no-new-privileges:true"]

  env = [
    "NODE_ROLE=bastion",
    "AUTHORIZED_KEY=${trimspace(tls_private_key.fleet.public_key_openssh)}",
  ]

  capabilities {
    drop = ["ALL"]
    add  = local.node_caps
  }

  healthcheck {
    test         = ["CMD-SHELL", "ss -ltn | grep -q ':22 '"]
    interval     = "10s"
    timeout      = "3s"
    retries      = 3
    start_period = "5s"
  }

  # SSH is published on loopback only
  ports {
    internal = 22
    external = var.bastion_port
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

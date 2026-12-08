locals {
  probe_targets = concat(
    [for c in docker_container.app : "http://${c.name}/health"],
    ["http://${local.prefix}-lb/health"]
  )
}

resource "random_password" "grafana" {
  count   = var.enable_monitoring ? 1 : 0
  length  = 20
  special = false
}

# keep_locally: never try to remove shared public images on destroy
resource "docker_image" "prometheus" {
  count        = var.enable_monitoring ? 1 : 0
  name         = "prom/prometheus:v3.5.0"
  keep_locally = true
}

resource "docker_image" "grafana" {
  count        = var.enable_monitoring ? 1 : 0
  name         = "grafana/grafana:12.0.2"
  keep_locally = true
}

resource "docker_image" "blackbox" {
  count        = var.enable_monitoring ? 1 : 0
  name         = "prom/blackbox-exporter:v0.25.0"
  keep_locally = true
}

resource "docker_volume" "prometheus_data" {
  count = var.enable_monitoring ? 1 : 0
  name  = "${local.prefix}-prometheus-data"

  dynamic "labels" {
    for_each = local.labels
    content {
      label = labels.key
      value = labels.value
    }
  }
}

resource "docker_volume" "grafana_data" {
  count = var.enable_monitoring ? 1 : 0
  name  = "${local.prefix}-grafana-data"

  dynamic "labels" {
    for_each = local.labels
    content {
      label = labels.key
      value = labels.value
    }
  }
}

resource "docker_container" "blackbox" {
  count         = var.enable_monitoring ? 1 : 0
  name          = "${local.prefix}-blackbox"
  image         = docker_image.blackbox[0].image_id
  restart       = "unless-stopped"
  must_run      = true
  memory        = 64
  memory_swap   = 64
  security_opts = ["no-new-privileges:true"]

  capabilities {
    drop = ["ALL"]
  }

  upload {
    file    = "/etc/blackbox_exporter/config.yml"
    content = file("${path.module}/templates/blackbox.yml")
  }

  healthcheck {
    test         = ["CMD-SHELL", "wget -q -O /dev/null http://localhost:9115/metrics"]
    interval     = "10s"
    timeout      = "3s"
    retries      = 3
    start_period = "5s"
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

resource "docker_container" "prometheus" {
  count         = var.enable_monitoring ? 1 : 0
  name          = "${local.prefix}-prometheus"
  image         = docker_image.prometheus[0].image_id
  restart       = "unless-stopped"
  must_run      = true
  memory        = 256
  memory_swap   = 256
  security_opts = ["no-new-privileges:true"]

  depends_on = [docker_container.blackbox]

  command = [
    "--config.file=/etc/prometheus/prometheus.yml",
    "--storage.tsdb.path=/prometheus",
    "--storage.tsdb.retention.time=2d",
  ]

  capabilities {
    drop = ["ALL"]
  }

  upload {
    file = "/etc/prometheus/prometheus.yml"
    content = templatefile("${path.module}/templates/prometheus.yml.tftpl", {
      prefix  = local.prefix
      targets = local.probe_targets
    })
  }

  upload {
    file    = "/etc/prometheus/alerts.yml"
    content = file("${path.module}/templates/alerts.yml")
  }

  healthcheck {
    test         = ["CMD-SHELL", "wget -q -O /dev/null http://localhost:9090/-/healthy"]
    interval     = "10s"
    timeout      = "3s"
    retries      = 3
    start_period = "10s"
  }

  volumes {
    volume_name    = docker_volume.prometheus_data[0].name
    container_path = "/prometheus"
  }

  ports {
    internal = 9090
    external = var.prometheus_port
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

resource "docker_container" "grafana" {
  count         = var.enable_monitoring ? 1 : 0
  name          = "${local.prefix}-grafana"
  image         = docker_image.grafana[0].image_id
  restart       = "unless-stopped"
  must_run      = true
  memory        = 256
  memory_swap   = 256
  security_opts = ["no-new-privileges:true"]

  depends_on = [docker_container.prometheus]

  env = [
    "GF_SECURITY_ADMIN_USER=admin",
    "GF_SECURITY_ADMIN_PASSWORD=${random_password.grafana[0].result}",
    "GF_USERS_ALLOW_SIGN_UP=false",
    "GF_ANALYTICS_REPORTING_ENABLED=false",
    "GF_ANALYTICS_CHECK_FOR_UPDATES=false",
  ]

  capabilities {
    drop = ["ALL"]
  }

  upload {
    file = "/etc/grafana/provisioning/datasources/datasource.yml"
    content = templatefile("${path.module}/templates/grafana-datasource.yml.tftpl", {
      prefix = local.prefix
    })
  }

  upload {
    file    = "/etc/grafana/provisioning/dashboards/dashboards.yml"
    content = file("${path.module}/templates/grafana-dashboards.yml")
  }

  upload {
    file    = "/etc/grafana/provisioning/dashboards/fleet.json"
    content = file("${path.module}/templates/fleet-dashboard.json")
  }

  healthcheck {
    test         = ["CMD-SHELL", "wget -q -O /dev/null http://localhost:3000/api/health"]
    interval     = "10s"
    timeout      = "3s"
    retries      = 3
    start_period = "20s"
  }

  volumes {
    volume_name    = docker_volume.grafana_data[0].name
    container_path = "/var/lib/grafana"
  }

  ports {
    internal = 3000
    external = var.grafana_port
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

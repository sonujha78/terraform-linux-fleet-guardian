resource "docker_network" "public" {
  name = "${local.prefix}-public"

  dynamic "labels" {
    for_each = local.labels
    content {
      label = labels.key
      value = labels.value
    }
  }
}

# internal = true: no internet access and not reachable from the host directly
resource "docker_network" "private" {
  name     = "${local.prefix}-private"
  internal = true

  dynamic "labels" {
    for_each = local.labels
    content {
      label = labels.key
      value = labels.value
    }
  }
}

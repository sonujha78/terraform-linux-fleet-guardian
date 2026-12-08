locals {
  prefix = "fleet-${terraform.workspace}"

  labels = {
    project    = var.project_name
    workspace  = terraform.workspace
    managed-by = "terraform"
  }
}

locals {
  # Minimal Linux capabilities needed by sshd + nginx. Everything else is dropped.
  node_caps = ["CHOWN", "DAC_OVERRIDE", "KILL", "NET_BIND_SERVICE", "SETGID", "SETUID", "SYS_CHROOT"]
}

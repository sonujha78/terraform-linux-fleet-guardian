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
  node_caps = ["CAP_CHOWN", "CAP_DAC_OVERRIDE", "CAP_KILL", "CAP_NET_BIND_SERVICE", "CAP_SETGID", "CAP_SETUID", "CAP_SYS_CHROOT"]
}

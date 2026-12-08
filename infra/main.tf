locals {
  prefix = "fleet-${terraform.workspace}"

  labels = {
    project    = var.project_name
    workspace  = terraform.workspace
    managed-by = "terraform"
  }
}

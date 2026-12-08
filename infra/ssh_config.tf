resource "local_file" "ssh_config" {
  content = templatefile("${path.module}/templates/ssh_config.tftpl", {
    prefix       = local.prefix
    bastion_port = var.bastion_port
    key_path     = abspath(local_file.private_key.filename)
  })
  filename             = "${path.module}/.keys/${local.prefix}_ssh_config"
  file_permission      = "0600"
  directory_permission = "0700"
}

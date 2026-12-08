resource "tls_private_key" "fleet" {
  algorithm = "ED25519"
}

resource "local_file" "private_key" {
  content              = tls_private_key.fleet.private_key_openssh
  filename             = "${path.module}/.keys/${local.prefix}_ed25519"
  file_permission      = "0600"
  directory_permission = "0700"
}

resource "local_file" "public_key" {
  content              = tls_private_key.fleet.public_key_openssh
  filename             = "${path.module}/.keys/${local.prefix}_ed25519.pub"
  file_permission      = "0644"
  directory_permission = "0700"
}

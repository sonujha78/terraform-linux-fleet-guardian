output "public_network" {
  value = docker_network.public.name
}

output "private_network" {
  value = docker_network.private.name
}

output "base_image" {
  value = docker_image.base.name
}

output "ssh_private_key_path" {
  value = local_file.private_key.filename
}

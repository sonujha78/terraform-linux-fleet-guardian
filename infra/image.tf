resource "docker_image" "base" {
  name = "${local.prefix}-base:latest"

  build {
    context = "${path.module}/docker"
    label   = local.labels
  }

  # rebuild the image whenever any file in infra/docker changes
  triggers = {
    dir_sha1 = sha1(join("", [
      for f in sort(fileset("${path.module}/docker", "*")) :
      filesha1("${path.module}/docker/${f}")
    ]))
  }
}

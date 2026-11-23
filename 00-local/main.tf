# Phase 1: a local-only configuration. No cloud account needed.
# An nginx container serving a page whose text comes from a random name.

provider "docker" {} # uses your local Docker socket

# A random two-word name. Its value is generated once and then kept in state,
# so it stays the same on every later plan until this resource is replaced.
resource "random_pet" "name" {
  length = 2
}

resource "docker_image" "nginx" {
  name         = "nginx:1.30-alpine" # pin a tag; never :latest
  keep_locally = true                # don't delete the image on destroy
}

# Referencing random_pet.name.id creates an implicit dependency:
# the pet is created first, then this file.
resource "local_file" "index" {
  filename = "${path.module}/site/index.html"
  content  = "<h1>Hello from ${random_pet.name.id}</h1>\n"

  # Provider defaults are 0777 (world-writable). Read the plan, not just the code.
  file_permission      = "0644"
  directory_permission = "0755"
}

resource "docker_container" "web" {
  name  = "iaclab-${random_pet.name.id}"
  image = docker_image.nginx.image_id

  ports {
    internal = 80
    external = 8080 # change this and watch the plan say "forces replacement"
  }

  volumes {
    host_path      = abspath(dirname(local_file.index.filename))
    container_path = "/usr/share/nginx/html"
    read_only      = true
  }
}

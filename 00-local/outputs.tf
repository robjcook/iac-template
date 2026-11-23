output "url" {
  description = "Where the container serves the page."
  value       = "http://localhost:${docker_container.web.ports[0].external}"
}

output "container_name" {
  description = "Name of the running container."
  value       = docker_container.web.name
}

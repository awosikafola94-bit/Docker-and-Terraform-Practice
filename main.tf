terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 4.7.0"
    }
  }
}

provider "docker" {}

resource "docker_image" "local_web" {
  name = "my-local-web:latest"
  build {
    context = "."
  }
}

resource "docker_container" "web_server" {
  name  = "terraform-local-web"
  image = docker_image.local_web.image_id

  ports {
    internal = 8000
    external = 8080
  }
}

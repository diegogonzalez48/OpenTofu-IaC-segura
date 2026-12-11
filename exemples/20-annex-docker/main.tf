# Annex · Docker: un contenidor nginx amb bastionament.
# Requisit: Docker Engine a l'equip i el teu usuari amb accés al socket.

terraform {
  required_version = ">= 1.11.0"

  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 4.7"
    }
  }
}

provider "docker" {
  host = "unix:///var/run/docker.sock"
}

variable "imatge" {
  description = "Imatge del contenidor. En producció, fixa-la per digest (…@sha256:…): una etiqueta pot canviar sense avís."
  type        = string
  default     = "docker.io/nginxinc/nginx-unprivileged:stable-alpine"
}

resource "docker_image" "web" {
  name         = var.imatge
  keep_locally = true
}

resource "docker_container" "web" {
  name  = "web-segur"
  image = docker_image.web.image_id

  user      = "101:101" # mai root dins del contenidor
  read_only = true      # sistema de fitxers de només lectura
  must_run  = true
  restart   = "unless-stopped"

  capabilities {
    drop = ["ALL"] # cap capacitat de nucli
  }

  security_opts = ["no-new-privileges:true"]

  # Carpetes temporals en memòria per a les que nginx necessita escriure.
  tmpfs = {
    "/tmp"             = "rw,noexec,nosuid,size=16m"
    "/var/cache/nginx" = "rw,noexec,nosuid,size=16m"
  }

  ports {
    internal = 8080
    external = 8080
    ip       = "127.0.0.1" # només accessible des de l'equip local
  }

  memory     = 128
  cpu_shares = 256
}

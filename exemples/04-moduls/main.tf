# 04 · Mòduls, for_each i count
# Reutilitza el mòdul cloud-init-segur per a diversos servidors a la vegada.

terraform {
  required_version = ">= 1.11.0"

  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

variable "claus_ssh" {
  description = "Les teves claus públiques (ssh-ed25519 ...)."
  type        = list(string)
}

variable "servidors" {
  description = "Servidor => família de sistema operatiu."
  type        = map(string)
  default = {
    ubu01  = "ubuntu"
    alma01 = "almalinux"
  }
}

variable "copies_web" {
  description = "Nombre de servidors web idèntics (exemple de count)."
  type        = number
  default     = 2
}

# for_each: una instància del mòdul per element del mapa. La clau (ubu01…) en fa d'identificador estable.
module "cloud_init" {
  source   = "../moduls/cloud-init-segur"
  for_each = var.servidors

  familia   = each.value
  nom_host  = each.key
  claus_ssh = var.claus_ssh
}

# count: N còpies numerades (web-1, web-2…). Útil quan totes són iguals.
module "web" {
  source = "../moduls/cloud-init-segur"
  count  = var.copies_web

  familia          = "ubuntu"
  nom_host         = "web-${count.index + 1}"
  claus_ssh        = var.claus_ssh
  ports_tcp_oberts = [22, 443]
  paquets_extra    = ["nginx"]
}

resource "local_file" "user_data" {
  for_each = merge(
    { for k, m in module.cloud_init : k => m.user_data },
    { for i, m in module.web : "web-${i + 1}" => m.user_data },
  )

  filename        = "${path.module}/sortida/${each.key}.yaml"
  content         = each.value
  file_permission = "0600"
}

output "resum" {
  value = { for k, m in module.cloud_init : k => m.resum }
}

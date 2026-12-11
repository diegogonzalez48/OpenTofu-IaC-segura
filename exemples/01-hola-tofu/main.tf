# 01 · Hola, OpenTofu
# Primer projecte sense núvol ni credencials: crea un nom aleatori i un fitxer local.
# Cicle: tofu init → tofu plan → tofu apply → tofu destroy

terraform {
  required_version = ">= 1.11.0"

  required_providers {
    random = {
      source  = "hashicorp/random"
      version = "~> 3.7" # admet 3.7, 3.8… però mai la 4.0 (canvis incompatibles)
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

# Un recurs = una peça d'infraestructura que OpenTofu crea, vigila i destrueix.
resource "random_pet" "servidor" {
  length    = 2
  separator = "-"
}

resource "local_file" "benvinguda" {
  filename        = "${path.module}/sortida/benvinguda.txt"
  content         = "Hola! El teu primer servidor es dirà ${random_pet.servidor.id}.\n"
  file_permission = "0640" # mínim privilegi també als fitxers locals
}

output "nom_servidor" {
  description = "Nom generat a l'atzar."
  value       = random_pet.servidor.id
}

# 05 · Secrets: on acaben els valors sensibles?
# Executa-ho, i després:  tofu state pull | grep -A2 '"result"'
# Veuràs la contrasenya EN CLAR dins l'estat, encara que l'output digui (sensitive).

terraform {
  required_version = ">= 1.11.0"

  required_providers {
    random = {
      source  = "hashicorp/random"
      version = "~> 3.7"
    }
  }
}

# ❌ Recurs: el valor es desa a l'estat (cal xifrar l'estat o evitar-ho).
resource "random_password" "a_l_estat" {
  length = 20
}

# ✅ Recurs efímer (OpenTofu ≥ 1.11): es genera a cada execució i NO es desa ni a l'estat ni al pla.
# Només es pot fer servir en llocs efímers: configuració de proveïdors, atributs «write-only»
# (p. ex. secret_string_wo a AWS, vegeu 10-aws-academy) o altres valors efímers.
ephemeral "random_password" "efimer" {
  length = 20
}

# ✅ Variable efímera: per a tokens que només calen mentre s'executa OpenTofu.
variable "token_api" {
  description = "Token que només es fa servir durant l'execució (p. ex. per configurar un proveïdor)."
  type        = string
  sensitive   = true
  ephemeral   = true
  default     = null
}

output "contrasenya" {
  description = "Marcada com a sensible: no surt per pantalla, però SÍ és a l'estat."
  value       = random_password.a_l_estat.result
  sensitive   = true
}

# 03 · Estat xifrat
# OpenTofu (des de la 1.7) pot xifrar el fitxer d'estat i els plans desats.
# La frase de pas arriba per variable d'entorn:  export TF_VAR_frase_estat='mínim 16 caràcters'

terraform {
  required_version = ">= 1.11.0"

  required_providers {
    random = {
      source  = "hashicorp/random"
      version = "~> 3.7"
    }
  }

  encryption {
    # 1. D'on surt la clau: PBKDF2 la deriva de la frase de pas.
    key_provider "pbkdf2" "frase" {
      passphrase = var.frase_estat
    }

    # 2. Com es xifra: AES-GCM (xifratge autenticat: detecta manipulacions).
    method "aes_gcm" "principal" {
      keys = key_provider.pbkdf2.frase
    }

    # Només durant la migració d'un estat que encara és en clar.
    method "unencrypted" "migracio" {}

    # 3. Què es xifra: l'estat i els plans.
    state {
      method   = method.aes_gcm.principal
      enforced = true # mai no escriu l'estat en clar

      # Descomenta per migrar un estat antic sense xifrar; després torna-ho a comentar.
      # fallback {
      #   method = method.unencrypted.migracio
      # }
    }

    plan {
      method   = method.aes_gcm.principal
      enforced = true
    }
  }
}

variable "frase_estat" {
  description = "Frase de pas per xifrar l'estat (mínim 16 caràcters)."
  type        = string
  sensitive   = true

  validation {
    condition     = length(var.frase_estat) >= 16
    error_message = "La frase de pas ha de tenir com a mínim 16 caràcters."
  }
}

# Aquest recurs desa un secret a l'estat: és justament el que volem protegir.
resource "random_password" "bd" {
  length  = 24
  special = true
}

output "longitud" {
  description = "Només la longitud: no revela la contrasenya, per això es pot treure la marca de sensible."
  value       = nonsensitive(length(random_password.bd.result))
}

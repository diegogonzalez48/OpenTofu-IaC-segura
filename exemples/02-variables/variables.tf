variable "entorn" {
  description = "Entorn de treball: lab, proves o produccio."
  type        = string
  default     = "lab"

  validation {
    condition     = contains(["lab", "proves", "produccio"], var.entorn)
    error_message = "L'entorn ha de ser lab, proves o produccio."
  }
}

variable "domini" {
  description = "Domini intern de l'organització simulada."
  type        = string
  default     = "empresa.lab"
}

variable "servidors" {
  description = "Inventari de servidors: nom => característiques."
  type = map(object({
    so      = string
    ip      = string
    rol     = string
    memoria = optional(number, 2048) # MiB; si no s'indica, 2 GiB
  }))

  validation {
    condition     = alltrue([for s in values(var.servidors) : contains(["ubuntu-26.04", "almalinux-10", "windows-2025"], s.so)])
    error_message = "Sistemes admesos: ubuntu-26.04, almalinux-10 i windows-2025 (versions amb suport llarg)."
  }

  validation {
    condition     = alltrue([for s in values(var.servidors) : can(cidrhost("${s.ip}/32", 0))])
    error_message = "Alguna IP no és una adreça IPv4 vàlida."
  }
}

variable "contrasenya_inicial" {
  description = "Exemple de valor secret: no surt mai a la pantalla del plan."
  type        = string
  sensitive   = true
  default     = null
  nullable    = true
}

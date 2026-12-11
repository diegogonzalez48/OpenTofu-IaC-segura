variable "regio" {
  description = "Regió del Learner Lab (us-east-1 o us-west-2)."
  type        = string
  default     = "us-east-1"

  validation {
    condition     = contains(["us-east-1", "us-west-2"], var.regio)
    error_message = "El Learner Lab només permet us-east-1 i us-west-2."
  }
}

variable "prefix" {
  description = "Prefix curt per als noms dels recursos."
  type        = string
  default     = "asix2"

  validation {
    condition     = can(regex("^[a-z0-9-]{3,20}$", var.prefix))
    error_message = "Prefix: 3-20 caràcters en minúscules, xifres o guions."
  }
}

variable "cidr_vpc" {
  description = "Rang de la VPC."
  type        = string
  default     = "10.60.0.0/16"
}

variable "claus_ssh" {
  description = "Claus públiques SSH (ssh-ed25519 ...). Només s'usen si acces_ssh = true."
  type        = list(string)
  default     = []
}

variable "acces_ssh" {
  description = "Obre el port 22 només des de la teva IP. Per defecte NO: s'administra amb Session Manager (SSM)."
  type        = bool
  default     = false
}

variable "ip_admin" {
  description = "La teva IP pública en format /32 (p. ex. 203.0.113.7/32). Només cal amb acces_ssh o acces_rdp."
  type        = string
  default     = null

  validation {
    condition     = var.ip_admin == null || (can(cidrhost(var.ip_admin, 0)) && endswith(coalesce(var.ip_admin, "x"), "/32"))
    error_message = "Ha de ser una única adreça amb /32. 0.0.0.0/0 obriria el servei a tot internet."
  }
}

variable "servidors_linux" {
  description = "Servidors Linux: nom => família (ubuntu o almalinux) i mida."
  type = map(object({
    familia = string
    tipus   = optional(string, "t3.micro")
    disc_gb = optional(number, 10)
  }))
  default = {
    ubu01  = { familia = "ubuntu" }
    alma01 = { familia = "almalinux" }
  }
}

variable "crea_windows" {
  description = "Crea un Windows Server 2025 (gasta més crèdit: t3.medium i 50 GB)."
  type        = bool
  default     = false
}

variable "acces_rdp" {
  description = "Obre RDP (3389) només des d'ip_admin. Per defecte NO: es fa servir Fleet Manager (SSM)."
  type        = bool
  default     = false
}

variable "crea_secret" {
  description = "Exemple d'atribut write-only: desa una contrasenya a Secrets Manager sense que passi per l'estat."
  type        = bool
  default     = false
}

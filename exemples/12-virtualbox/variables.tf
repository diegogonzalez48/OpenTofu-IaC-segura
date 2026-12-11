variable "vboxmanage" {
  description = "Ordre VBoxManage (al PATH o ruta completa)."
  type        = string
  default     = "VBoxManage"
}

variable "carpeta" {
  description = "Carpeta on es desen imatges, discs i màquines (fora del repositori)."
  type        = string
  default     = "~/VirtualBox VMs/opentofu"
}

variable "claus_ssh" {
  description = "Claus públiques per a l'usuari admin."
  type        = list(string)
}

variable "imatges" {
  description = "Imatges cloud oficials amb la seva suma sha256 (obligatòria: el guió no continua sense verificar)."
  type = map(object({
    url    = string
    sha256 = string
  }))

  validation {
    condition     = alltrue([for i in values(var.imatges) : can(regex("^[0-9a-f]{64}$", i.sha256)) && startswith(i.url, "https://")])
    error_message = "Cada imatge necessita una URL https:// i una suma sha256 de 64 caràcters hexadecimals."
  }
}

variable "servidors" {
  description = "Màquines: nom => família, recursos i port SSH local (127.0.0.1:port → 22)."
  type = map(object({
    familia  = string
    cpus     = optional(number, 2)
    memoria  = optional(number, 2048)
    disc_gb  = optional(number, 20)
    port_ssh = number
  }))
  default = {
    ubu01  = { familia = "ubuntu", port_ssh = 2222 }
    alma01 = { familia = "almalinux", port_ssh = 2223 }
  }

  validation {
    condition     = alltrue([for k, s in var.servidors : can(regex("^[a-z0-9-]{1,30}$", k)) && s.port_ssh > 1024 && s.port_ssh < 65536])
    error_message = "Noms en minúscules (sense espais) i ports SSH locals entre 1025 i 65535."
  }

  validation {
    condition     = length(distinct([for s in values(var.servidors) : s.port_ssh])) == length(var.servidors)
    error_message = "Cada màquina necessita un port SSH local diferent."
  }
}

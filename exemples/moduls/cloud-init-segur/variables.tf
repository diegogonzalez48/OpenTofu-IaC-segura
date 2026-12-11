variable "familia" {
  description = "Família del sistema operatiu convidat: ubuntu (26.04 LTS) o almalinux (10)."
  type        = string

  validation {
    condition     = contains(["ubuntu", "almalinux"], var.familia)
    error_message = "La família ha de ser \"ubuntu\" o \"almalinux\"."
  }
}

variable "nom_host" {
  description = "Nom curt de la màquina (RFC 1123: minúscules, xifres i guions)."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?$", var.nom_host))
    error_message = "Nom de host no vàlid: només minúscules, xifres i guions (màx. 63)."
  }
}

variable "usuari_admin" {
  description = "Usuari d'administració que es crea (mai root)."
  type        = string
  default     = "admin"

  validation {
    condition     = can(regex("^[a-z_][a-z0-9_-]{0,31}$", var.usuari_admin)) && !contains(["root", "admin1234"], var.usuari_admin)
    error_message = "Usuari no vàlid o prohibit (root no es pot fer servir)."
  }
}

variable "claus_ssh" {
  description = "Claus públiques SSH autoritzades. Només algorismes moderns (Ed25519, ECDSA o claus FIDO2 sk-). Pot ser buida si no s'obre el port 22 (accés per SSM o consola)."
  type        = list(string)
  default     = []

  validation {
    condition = alltrue([
      for k in var.claus_ssh :
      can(regex("^(ssh-ed25519|ecdsa-sha2-nistp(256|384|521)|sk-ssh-ed25519@openssh\\.com|sk-ecdsa-sha2-nistp256@openssh\\.com) [A-Za-z0-9+/=]+", k))
    ])
    error_message = "Clau rebutjada: fes servir ssh-ed25519, ECDSA o una clau FIDO2 (sk-). Les ssh-rsa no s'accepten."
  }
}

variable "ports_tcp_oberts" {
  description = "Ports TCP que el tallafocs local (ufw o firewalld) deixa entrar. Llista buida = cap (p. ex. si s'administra per SSM)."
  type        = list(number)
  default     = [22]

  validation {
    condition     = alltrue([for p in var.ports_tcp_oberts : p >= 1 && p <= 65535 && floor(p) == p])
    error_message = "Cada port ha de ser un enter entre 1 i 65535."
  }
}

variable "paquets_extra" {
  description = "Paquets addicionals que s'instal·len a la primera arrencada."
  type        = list(string)
  default     = []
}

variable "serveis_activar" {
  description = "Serveis systemd que s'activen en acabar (p. ex. qemu-guest-agent a Proxmox)."
  type        = list(string)
  default     = []

  validation {
    condition     = alltrue([for s in var.serveis_activar : can(regex("^[A-Za-z0-9@._-]+$", s))])
    error_message = "Nom de servei no vàlid."
  }
}

variable "zona_horaria" {
  description = "Zona horària del sistema (important per correlacionar registres)."
  type        = string
  default     = "Europe/Madrid"
}

variable "agent_ssm" {
  description = "Instal·la l'agent d'AWS Systems Manager (només cal a AlmaLinux sobre AWS; Ubuntu ja el porta)."
  type        = bool
  default     = false
}

variable "pve_endpoint" {
  description = "URL de l'API de Proxmox VE."
  type        = string
  default     = "https://192.168.150.10:8006/"

  validation {
    condition     = startswith(var.pve_endpoint, "https://")
    error_message = "L'API s'ha de cridar per HTTPS."
  }
}

variable "pve_tls_insegur" {
  description = "Desactiva la verificació del certificat. Només en un laboratori aïllat i de manera temporal."
  type        = bool
  default     = false
}

variable "pve_usuari_ssh" {
  description = "Usuari Linux del node que pot escriure a la carpeta de snippets."
  type        = string
  default     = "tofu"
}

variable "node" {
  description = "Nom del node de Proxmox."
  type        = string
  default     = "pve01"
}

variable "magatzem_imatges" {
  description = "Magatzem per a imatges, ISOs i snippets (ha de tenir activats els continguts Import i Snippets)."
  type        = string
  default     = "local"
}

variable "magatzem_discs" {
  description = "Magatzem per als discs de les màquines."
  type        = string
  default     = "local-lvm"
}

variable "pont" {
  description = "Pont de xarxa (VLAN-aware)."
  type        = string
  default     = "vmbr0"
}

variable "vlan" {
  description = "VLAN dels servidors (convenció del curs: VLAN 10, 10.10.10.0/24)."
  type        = number
  default     = 10
}

variable "passarella" {
  type    = string
  default = "10.10.10.1"
}

variable "dns" {
  description = "Servidors DNS (dc01 del domini empresa.lab)."
  type        = list(string)
  default     = ["10.10.10.10"]
}

variable "xarxa_admin" {
  description = "Xarxa des d'on es permet SSH al tallafocs de Proxmox."
  type        = string
  default     = "192.168.150.0/24"
}

variable "claus_ssh" {
  description = "Claus públiques per a l'usuari admin de les màquines."
  type        = list(string)
}

variable "servidors" {
  description = "Màquines a crear."
  type = map(object({
    vm_id   = number
    familia = string
    ip_cidr = string
    cores   = optional(number, 2)
    memoria = optional(number, 2048)
    disc_gb = optional(number, 20)
  }))
  default = {
    alma01 = { vm_id = 121, familia = "almalinux", ip_cidr = "10.10.10.21/24" }
    ubu01  = { vm_id = 122, familia = "ubuntu", ip_cidr = "10.10.10.22/24" }
  }

  validation {
    condition     = alltrue([for s in values(var.servidors) : s.vm_id >= 100 && s.vm_id < 1000000000])
    error_message = "Els VMID de Proxmox comencen a 100."
  }
}

variable "imatges" {
  description = "Imatges cloud oficials. La suma de verificació (sha256) es copia del fitxer CHECKSUM/SHA256SUMS de cada projecte."
  type = map(object({
    url    = string
    fitxer = string
    sha256 = optional(string)
  }))
  default = {
    ubuntu = {
      url    = "https://cloud-images.ubuntu.com/resolute/current/resolute-server-cloudimg-amd64.img"
      fitxer = "resolute-server-cloudimg-amd64.qcow2" # Proxmox necessita l'extensió real per importar-la
    }
    almalinux = {
      # Variant x86_64_v2: la que arrenca en CPU antigues (p. ex. Opteron 6200/6300 del laboratori).
      url    = "https://repo.almalinux.org/almalinux/10/cloud/x86_64_v2/images/AlmaLinux-10-GenericCloud-latest.x86_64_v2.qcow2"
      fitxer = "almalinux-10-genericcloud-x86_64_v2.qcow2"
    }
  }
}

variable "crea_windows" {
  description = "Clona un Windows Server 2025 a partir d'una plantilla preparada (sysprep + cloudbase-init)."
  type        = bool
  default     = false
}

variable "plantilla_windows_id" {
  description = "VMID de la plantilla de Windows Server 2025."
  type        = number
  default     = 9025
}

terraform {
  required_version = ">= 1.11.0"

  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = "~> 0.125.2" # en versions 0.x, fixem també la menor: poden trencar compatibilitat
    }
  }
}

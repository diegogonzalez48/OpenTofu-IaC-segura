# Windows Server 2025: no hi ha imatge cloud oficial, així que es clona una plantilla
# preparada a mà (instal·lació + drivers VirtIO + cloudbase-init + sysprep). Vegeu la pàgina 3.2.
resource "proxmox_virtual_environment_vm" "windows" {
  count = var.crea_windows ? 1 : 0

  name      = "dc01"
  tags      = ["opentofu", "windows"]
  node_name = var.node
  vm_id     = 110

  machine         = "q35"
  bios            = "ovmf"
  stop_on_destroy = true

  clone {
    vm_id = var.plantilla_windows_id
    full  = true
  }

  cpu {
    cores = 2
    type  = "x86-64-v2-AES"
  }

  memory {
    dedicated = 4096
  }

  # TPM 2.0 virtual i Secure Boot: requisits i bona pràctica a Windows Server 2025.
  tpm_state {
    datastore_id = var.magatzem_discs
    version      = "v2.0"
  }

  efi_disk {
    datastore_id      = var.magatzem_discs
    type              = "4m"
    pre_enrolled_keys = true
  }

  agent {
    enabled = true
  }

  network_device {
    bridge   = var.pont
    vlan_id  = var.vlan
    firewall = true
  }

  operating_system {
    type = "win11" # el tipus que fa servir Proxmox també per a Windows Server 2022/2025
  }

  initialization {
    datastore_id = var.magatzem_discs
    ip_config {
      ipv4 {
        address = "10.10.10.10/24"
        gateway = var.passarella
      }
    }
  }
}

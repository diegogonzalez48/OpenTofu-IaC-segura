resource "proxmox_virtual_environment_vm" "linux" {
  for_each = var.servidors

  name        = each.key
  description = "Gestionada per OpenTofu. No la modifiquis a mà."
  tags        = ["opentofu", each.value.familia]
  node_name   = var.node
  vm_id       = each.value.vm_id

  machine         = "q35"
  bios            = "ovmf" # UEFI
  on_boot         = true
  stop_on_destroy = true
  scsi_hardware   = "virtio-scsi-single"

  # Arrencada segura (Secure Boot) amb les claus de Microsoft preinstal·lades:
  # Ubuntu i AlmaLinux tenen el carregador signat.
  efi_disk {
    datastore_id      = var.magatzem_discs
    type              = "4m"
    pre_enrolled_keys = true
  }

  cpu {
    cores = each.value.cores
    type  = "x86-64-v2-AES" # compatible amb els Opteron x86-64-v2 del servidor del laboratori
  }

  memory {
    dedicated = each.value.memoria
  }

  agent {
    enabled = true
    timeout = "10m"
  }

  disk {
    datastore_id = var.magatzem_discs
    import_from  = proxmox_download_file.imatge[each.value.familia].id
    interface    = "virtio0"
    iothread     = true
    discard      = "on"
    size         = each.value.disc_gb
  }

  network_device {
    bridge   = var.pont
    vlan_id  = var.vlan
    firewall = true # activa el tallafocs de Proxmox en aquesta targeta
  }

  operating_system {
    type = "l26"
  }

  serial_device {}

  initialization {
    datastore_id = var.magatzem_discs

    ip_config {
      ipv4 {
        address = each.value.ip_cidr
        gateway = var.passarella
      }
    }

    dns {
      servers = var.dns
    }

    user_data_file_id = proxmox_virtual_environment_file.user_data[each.key].id
  }
}

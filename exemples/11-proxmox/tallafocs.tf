# Tallafocs de Proxmox per màquina: una segona capa, independent del sistema convidat.
# Si algú desactiva ufw/firewalld dins la VM, aquest filtre continua actiu.

resource "proxmox_virtual_environment_firewall_options" "linux" {
  for_each = var.servidors

  node_name = var.node
  vm_id     = proxmox_virtual_environment_vm.linux[each.key].vm_id

  enabled       = true
  input_policy  = "DROP"
  output_policy = "ACCEPT"
  dhcp          = false
  macfilter     = true  # la VM no pot canviar la seva MAC (anti-spoofing)
  ipfilter      = false # exercici: activa'l després de crear l'IPSet ipfilter-net0 amb la IP de la VM
  log_level_in  = "info"
}

resource "proxmox_virtual_environment_firewall_rules" "linux" {
  for_each = var.servidors

  node_name = var.node
  vm_id     = proxmox_virtual_environment_vm.linux[each.key].vm_id

  rule {
    type    = "in"
    action  = "ACCEPT"
    proto   = "tcp"
    dport   = "22"
    source  = var.xarxa_admin
    comment = "SSH des de la xarxa d'administració"
    log     = "info"
  }

  rule {
    type    = "in"
    action  = "ACCEPT"
    proto   = "icmp"
    comment = "Ping per a diagnosi"
  }

  depends_on = [proxmox_virtual_environment_firewall_options.linux]
}

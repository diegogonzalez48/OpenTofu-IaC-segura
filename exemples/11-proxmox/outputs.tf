output "maquines" {
  description = "Màquines creades i adreces que ha informat l'agent."
  value = {
    for k, vm in proxmox_virtual_environment_vm.linux : k => {
      vm_id = vm.vm_id
      ip    = var.servidors[k].ip_cidr
      ssh   = "ssh admin@${split("/", var.servidors[k].ip_cidr)[0]}"
    }
  }
}

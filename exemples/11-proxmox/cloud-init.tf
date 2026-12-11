module "cloud_init" {
  source   = "../moduls/cloud-init-segur"
  for_each = var.servidors

  familia          = each.value.familia
  nom_host         = each.key
  claus_ssh        = var.claus_ssh
  ports_tcp_oberts = [22]
  paquets_extra    = ["qemu-guest-agent"]
  serveis_activar  = ["qemu-guest-agent"]
}

# El fitxer cloud-init es desa com a «snippet» al node (via SSH).
resource "proxmox_virtual_environment_file" "user_data" {
  for_each = var.servidors

  node_name    = var.node
  datastore_id = var.magatzem_imatges
  content_type = "snippets"

  source_raw {
    data      = module.cloud_init[each.key].user_data
    file_name = "${each.key}-user-data.yaml"
  }
}

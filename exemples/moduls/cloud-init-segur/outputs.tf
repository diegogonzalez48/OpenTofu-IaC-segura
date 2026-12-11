output "user_data" {
  description = "Contingut cloud-init llest per passar a la màquina (user_data a AWS, snippet a Proxmox, ISO NoCloud a VirtualBox)."
  value       = "#cloud-config\n${yamlencode(local.cloud_config)}"

  precondition {
    condition     = length(var.claus_ssh) > 0 || !contains(var.ports_tcp_oberts, 22)
    error_message = "Si obres el port 22 cal com a mínim una clau pública: sense contrasenyes, l'única entrada és la clau."
  }
}

output "resum" {
  description = "Resum llegible del que configura el mòdul."
  value = {
    familia      = var.familia
    host         = var.nom_host
    usuari       = var.usuari_admin
    ports_oberts = var.ports_tcp_oberts
    paquets      = local.cloud_config.packages
  }
}

# VirtualBox no té un proveïdor oficial mantingut. Fem servir l'eina oficial (VBoxManage)
# des d'OpenTofu amb terraform_data + guions. OpenTofu continua sabent què ha creat
# i ho destrueix amb «tofu destroy».
#
# Seguretat: els valors passen als guions per VARIABLES D'ENTORN, mai enganxats dins l'ordre,
# per evitar la injecció d'ordres (un nom com «x; rm -rf ~» no s'executaria mai).

locals {
  carpeta = pathexpand(var.carpeta)
  ostype  = { ubuntu = "Ubuntu_64", almalinux = "RedHat_64" }
}

module "cloud_init" {
  source   = "../moduls/cloud-init-segur"
  for_each = var.servidors

  familia          = each.value.familia
  nom_host         = each.key
  claus_ssh        = var.claus_ssh
  ports_tcp_oberts = [22]
}

# Fitxers NoCloud: cloud-init els llegeix d'un CD amb l'etiqueta CIDATA.
resource "local_file" "user_data" {
  for_each        = var.servidors
  filename        = "${local.carpeta}/${each.key}/seed/user-data"
  content         = module.cloud_init[each.key].user_data
  file_permission = "0600"
}

resource "local_file" "meta_data" {
  for_each        = var.servidors
  filename        = "${local.carpeta}/${each.key}/seed/meta-data"
  content         = "instance-id: ${each.key}\nlocal-hostname: ${each.key}\n"
  file_permission = "0600"
}

# 1. Baixa i verifica cada imatge base (una per família).
resource "terraform_data" "imatge" {
  for_each = var.imatges

  triggers_replace = [each.value.sha256]

  provisioner "local-exec" {
    command = "${path.module}/scripts/descarrega-imatge.sh"
    environment = {
      URL    = each.value.url
      SHA256 = each.value.sha256
      DESTI  = "${local.carpeta}/imatges/${each.key}.qcow2"
    }
  }
}

# 2. Crea, configura i arrenca cada màquina.
resource "terraform_data" "vm" {
  for_each = var.servidors

  # Si canvia qualsevol d'aquests valors, la màquina es recrea.
  triggers_replace = [
    sha256(module.cloud_init[each.key].user_data),
    each.value.cpus,
    each.value.memoria,
    each.value.disc_gb,
    var.imatges[each.value.familia].sha256,
  ]

  # El que necessitarà el provisionador de destrucció (només pot llegir «self»).
  input = {
    nom        = each.key
    vboxmanage = var.vboxmanage
    carpeta    = local.carpeta
  }

  provisioner "local-exec" {
    command = "${path.module}/scripts/crea-vm.sh"
    environment = {
      VBOX     = var.vboxmanage
      NOM      = each.key
      CARPETA  = local.carpeta
      IMATGE   = "${local.carpeta}/imatges/${each.value.familia}.qcow2"
      OSTYPE   = local.ostype[each.value.familia]
      CPUS     = tostring(each.value.cpus)
      MEMORIA  = tostring(each.value.memoria)
      DISC_GB  = tostring(each.value.disc_gb)
      PORT_SSH = tostring(each.value.port_ssh)
    }
  }

  provisioner "local-exec" {
    when    = destroy
    command = "${path.module}/scripts/destrueix-vm.sh"
    environment = {
      VBOX    = self.input.vboxmanage
      NOM     = self.input.nom
      CARPETA = self.input.carpeta
    }
  }

  depends_on = [terraform_data.imatge, local_file.user_data, local_file.meta_data]
}

output "ssh" {
  description = "Ordres per connectar-te (el port només escolta a 127.0.0.1)."
  value       = { for k, s in var.servidors : k => "ssh -p ${s.port_ssh} admin@127.0.0.1" }
}

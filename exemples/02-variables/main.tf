# 02 · Variables, locals i sortides
# Genera un inventari (format INI d'Ansible) a partir d'un mapa de servidors.

locals {
  # Els locals són «variables internes»: càlculs que es fan servir diverses vegades.
  per_so = {
    for so in distinct([for s in values(var.servidors) : s.so]) :
    so => sort([for nom, s in var.servidors : nom if s.so == so])
  }

  etiquetes_comunes = {
    entorn     = var.entorn
    gestionat  = "opentofu"
    propietari = "asix2"
  }

  inventari = join("\n", flatten([
    for so, noms in local.per_so : concat(
      ["[${replace(so, ".", "_")}]"],
      [for n in noms : "${n}.${var.domini} ansible_host=${var.servidors[n].ip} rol=${var.servidors[n].rol}"],
      [""],
    )
  ]))
}

resource "local_file" "inventari" {
  filename        = "${path.module}/sortida/inventari-${var.entorn}.ini"
  content         = local.inventari
  file_permission = "0640"
}

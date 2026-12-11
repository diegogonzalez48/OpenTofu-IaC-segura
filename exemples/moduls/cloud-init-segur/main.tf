# Genera un fitxer cloud-init amb una línia base de bastionament:
#  - sense contrasenyes ni accés de root per SSH, només claus modernes;
#  - actualitzacions de seguretat automàtiques;
#  - tallafocs local que només obre els ports indicats.
#
# El YAML es construeix amb yamlencode() a partir d'objectes, no enganxant text:
# així cap valor d'entrada pot «injectar» directives noves al fitxer.

locals {
  es_ubuntu = var.familia == "ubuntu"

  grup_admin  = local.es_ubuntu ? "sudo" : "wheel"
  servei_ssh  = local.es_ubuntu ? "ssh" : "sshd"
  paquets_sos = local.es_ubuntu ? ["unattended-upgrades", "ufw"] : ["dnf-automatic", "firewalld"]

  sshd_bastionat = join("\n", [
    "# Gestionat per OpenTofu (mòdul cloud-init-segur)",
    "PermitRootLogin no",
    "PasswordAuthentication no",
    "KbdInteractiveAuthentication no",
    "PubkeyAuthentication yes",
    "X11Forwarding no",
    "MaxAuthTries 3",
    "LoginGraceTime 30",
    "AllowUsers ${var.usuari_admin}",
    "",
  ])

  ordres_tallafocs = local.es_ubuntu ? concat(
    ["ufw default deny incoming", "ufw default allow outgoing"],
    [for p in var.ports_tcp_oberts : "ufw allow ${p}/tcp"],
    ["ufw --force enable"],
    ) : concat(
    ["systemctl enable --now firewalld", "firewall-cmd --permanent --remove-service=cockpit || true"],
    [for p in var.ports_tcp_oberts : "firewall-cmd --permanent --add-port=${p}/tcp"],
    contains(var.ports_tcp_oberts, 22) ? [] : ["firewall-cmd --permanent --remove-service=ssh || true"],
    ["firewall-cmd --reload"],
  )

  ordres_actualitzacions = local.es_ubuntu ? [
    "systemctl enable --now unattended-upgrades",
    ] : [
    "sed -i 's/^apply_updates = .*/apply_updates = yes/' /etc/dnf/automatic.conf",
    "systemctl enable --now dnf-automatic.timer",
  ]

  ordres_ssm = (!local.es_ubuntu && var.agent_ssm) ? [
    "dnf install -y https://s3.amazonaws.com/ec2-downloads-windows/SSMAgent/latest/linux_amd64/amazon-ssm-agent.rpm",
    "systemctl enable --now amazon-ssm-agent",
  ] : []

  cloud_config = {
    hostname        = var.nom_host
    timezone        = var.zona_horaria
    ssh_pwauth      = false
    disable_root    = true
    package_update  = true
    package_upgrade = true
    packages        = distinct(concat(local.paquets_sos, var.paquets_extra))

    users = [{
      name                = var.usuari_admin
      groups              = [local.grup_admin]
      shell               = "/bin/bash"
      lock_passwd         = true
      sudo                = "ALL=(ALL) NOPASSWD:ALL" # no hi ha contrasenya: la protecció és la clau SSH
      ssh_authorized_keys = var.claus_ssh
    }]

    write_files = [{
      path        = "/etc/ssh/sshd_config.d/10-bastionat.conf"
      owner       = "root:root"
      permissions = "0600"
      content     = local.sshd_bastionat
    }]

    runcmd = concat(
      local.ordres_tallafocs,
      local.ordres_actualitzacions,
      local.ordres_ssm,
      [for s in var.serveis_activar : "systemctl enable --now ${s}"],
      ["systemctl restart ${local.servei_ssh}"],
    )
  }
}

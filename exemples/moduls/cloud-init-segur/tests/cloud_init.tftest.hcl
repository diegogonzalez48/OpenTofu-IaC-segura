# Proves del mòdul: s'executen amb «tofu test» des de la carpeta del mòdul.
# Com que el mòdul no crea recursos, n'hi ha prou amb command = plan.

variables {
  nom_host  = "web01"
  claus_ssh = ["ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIExempleDeClauPublicaPerALesProves alumne@aula"]
}

run "ubuntu_bastionat" {
  command = plan

  variables {
    familia = "ubuntu"
  }

  assert {
    condition     = startswith(output.user_data, "#cloud-config\n")
    error_message = "La primera línia ha de ser #cloud-config o cloud-init ignorarà el fitxer."
  }

  assert {
    condition     = strcontains(output.user_data, "PasswordAuthentication no")
    error_message = "L'SSH ha de tenir l'autenticació per contrasenya desactivada."
  }

  assert {
    condition     = strcontains(output.user_data, "ufw --force enable")
    error_message = "A Ubuntu s'ha d'activar ufw."
  }

  assert {
    condition     = contains(output.resum.paquets, "unattended-upgrades")
    error_message = "Cal instal·lar unattended-upgrades."
  }
}

run "almalinux_sense_ssh" {
  command = plan

  variables {
    familia          = "almalinux"
    ports_tcp_oberts = []
    agent_ssm        = true
  }

  assert {
    condition     = strcontains(output.user_data, "--remove-service=ssh")
    error_message = "Si no hi ha port 22 a la llista, firewalld ha de tancar l'SSH."
  }

  assert {
    condition     = strcontains(output.user_data, "amazon-ssm-agent")
    error_message = "Amb agent_ssm = true s'ha d'instal·lar l'agent d'SSM."
  }

  assert {
    condition     = contains(output.resum.paquets, "dnf-automatic")
    error_message = "A AlmaLinux cal dnf-automatic per a les actualitzacions."
  }
}

run "rebutja_claus_rsa" {
  command = plan

  variables {
    familia   = "ubuntu"
    claus_ssh = ["ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABAQExemple alumne@aula"]
  }

  expect_failures = [var.claus_ssh]
}

run "rebutja_root" {
  command = plan

  variables {
    familia      = "ubuntu"
    usuari_admin = "root"
  }

  expect_failures = [var.usuari_admin]
}

run "rebutja_nom_host_invalid" {
  command = plan

  variables {
    familia  = "ubuntu"
    nom_host = "Servidor_Web!"
  }

  expect_failures = [var.nom_host]
}

run "port_22_sense_claus" {
  command = plan

  variables {
    familia   = "ubuntu"
    claus_ssh = []
  }

  expect_failures = [output.user_data]
}

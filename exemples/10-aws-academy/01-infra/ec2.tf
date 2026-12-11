# cloud-init bastionat, reutilitzat del mòdul comú.
module "cloud_init" {
  source   = "../../moduls/cloud-init-segur"
  for_each = var.servidors_linux

  familia          = each.value.familia
  nom_host         = each.key
  usuari_admin     = "admin"
  claus_ssh        = var.claus_ssh
  ports_tcp_oberts = var.acces_ssh ? [22] : []
  agent_ssm        = each.value.familia == "almalinux" # l'AMI d'Alma no porta l'agent d'SSM
}

resource "aws_instance" "linux" {
  for_each = var.servidors_linux

  ami                    = local.ami_per_familia[each.value.familia]
  instance_type          = each.value.tipus
  subnet_id              = aws_subnet.publica.id
  vpc_security_group_ids = [aws_security_group.linux.id]
  iam_instance_profile   = data.aws_iam_instance_profile.lab.name

  user_data                   = module.cloud_init[each.key].user_data
  user_data_replace_on_change = true

  # IMDSv2 obligatori: protegeix les credencials de la instància contra atacs SSRF.
  metadata_options {
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
    http_endpoint               = "enabled"
  }

  root_block_device {
    volume_type           = "gp3"
    volume_size           = each.value.disc_gb
    encrypted             = true # disc xifrat en repòs
    delete_on_termination = true
  }

  tags = {
    Name = "${var.prefix}-${each.key}"
    SO   = each.value.familia
  }

  lifecycle {
    # Una AMI nova no ha de recrear el servidor sense que ho decidim.
    ignore_changes = [ami]
  }
}

resource "aws_instance" "windows" {
  count = var.crea_windows ? 1 : 0

  ami                    = data.aws_ami.windows.id
  instance_type          = "t3.medium"
  subnet_id              = aws_subnet.publica.id
  vpc_security_group_ids = [aws_security_group.windows.id]
  iam_instance_profile   = data.aws_iam_instance_profile.lab.name

  # Script PowerShell de bastionament a la primera arrencada.
  user_data = file("${path.module}/fitxers/windows-bastionat.ps1")

  # NO fem servir get_password_data: deixaria la contrasenya d'Administrador dins l'estat.
  # L'accés es fa amb Fleet Manager / Session Manager (SSM).

  metadata_options {
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
    http_endpoint               = "enabled"
  }

  root_block_device {
    volume_type = "gp3"
    volume_size = 50
    encrypted   = true
  }

  tags = {
    Name = "${var.prefix}-ws2025"
    SO   = "windows-server-2025"
  }

  lifecycle {
    ignore_changes = [ami]
  }
}

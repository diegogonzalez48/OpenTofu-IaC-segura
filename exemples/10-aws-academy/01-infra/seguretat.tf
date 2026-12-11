# Grups de seguretat = tallafocs amb estat davant de cada instància.
# Per defecte: cap entrada; sortida només HTTP/HTTPS (actualitzacions, SSM).

resource "aws_security_group" "linux" {
  name        = "${var.prefix}-sg-linux"
  description = "Servidors Linux: sense entrada per defecte"
  vpc_id      = aws_vpc.principal.id
  tags        = { Name = "${var.prefix}-sg-linux" }
}

resource "aws_security_group" "windows" {
  name        = "${var.prefix}-sg-windows"
  description = "Windows Server: sense entrada per defecte"
  vpc_id      = aws_vpc.principal.id
  tags        = { Name = "${var.prefix}-sg-windows" }
}

locals {
  grups = {
    linux   = aws_security_group.linux.id
    windows = aws_security_group.windows.id
  }
}

# Les regles es declaren com a recursos separats (una regla = un recurs): més fàcil de revisar als plans.
resource "aws_vpc_security_group_egress_rule" "https" {
  for_each          = local.grups
  security_group_id = each.value
  description       = "HTTPS de sortida (repositoris, SSM)"
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
  cidr_ipv4         = "0.0.0.0/0"
}

resource "aws_vpc_security_group_egress_rule" "http" {
  for_each          = local.grups
  security_group_id = each.value
  description       = "HTTP de sortida (alguns repositoris de paquets)"
  ip_protocol       = "tcp"
  from_port         = 80
  to_port           = 80
  cidr_ipv4         = "0.0.0.0/0"
}

resource "aws_vpc_security_group_ingress_rule" "ssh_admin" {
  count             = var.acces_ssh ? 1 : 0
  security_group_id = aws_security_group.linux.id
  description       = "SSH només des de la IP de l'administrador"
  ip_protocol       = "tcp"
  from_port         = 22
  to_port           = 22
  cidr_ipv4         = var.ip_admin

  lifecycle {
    precondition {
      condition     = var.ip_admin != null
      error_message = "Amb acces_ssh = true cal indicar ip_admin (la teva IP amb /32)."
    }
  }
}

resource "aws_vpc_security_group_ingress_rule" "rdp_admin" {
  count             = var.crea_windows && var.acces_rdp ? 1 : 0
  security_group_id = aws_security_group.windows.id
  description       = "RDP només des de la IP de l'administrador"
  ip_protocol       = "tcp"
  from_port         = 3389
  to_port           = 3389
  cidr_ipv4         = var.ip_admin

  lifecycle {
    precondition {
      condition     = var.ip_admin != null
      error_message = "Amb acces_rdp = true cal indicar ip_admin (la teva IP amb /32)."
    }
  }
}

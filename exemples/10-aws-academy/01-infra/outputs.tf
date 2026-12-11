output "linux" {
  description = "Servidors Linux i ordre per obrir-hi una sessió sense SSH."
  value = {
    for k, i in aws_instance.linux : k => {
      id         = i.id
      ip_publica = i.public_ip
      ip_privada = i.private_ip
      ami        = i.ami
      sessio     = "aws ssm start-session --region ${var.regio} --target ${i.id}"
    }
  }
}

output "windows" {
  description = "Windows Server 2025 (si s'ha creat). Entra-hi per Fleet Manager a la consola d'AWS."
  value = var.crea_windows ? {
    id         = aws_instance.windows[0].id
    ip_publica = aws_instance.windows[0].public_ip
  } : null
}

output "amis" {
  description = "AMI triada per a cada sistema (per documentar quina versió exacta s'ha desplegat)."
  value = {
    ubuntu    = data.aws_ami.ubuntu.name
    almalinux = data.aws_ami.almalinux.name
    windows   = data.aws_ami.windows.name
  }
}

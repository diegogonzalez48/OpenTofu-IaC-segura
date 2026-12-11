# Les imatges (AMI) es busquen per propietari oficial + patró de nom, i s'agafa la més recent.
# Fixar el propietari evita fer servir una AMI falsa amb el mateix nom publicada per un tercer.

data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-resolute-26.04-amd64-server-*"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }
}

data "aws_ami" "almalinux" {
  most_recent = true
  owners      = ["764336703387"] # AlmaLinux OS Foundation

  filter {
    name   = "name"
    values = ["AlmaLinux OS 10.* x86_64"]
  }
}

data "aws_ami" "windows" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["Windows_Server-2025-English-Full-Base-*"]
  }
}

data "aws_availability_zones" "disponibles" {
  state = "available"
}

# Perfil d'instància que el Learner Lab ja té creat (no deixa crear rols IAM).
# Porta el permís de Session Manager: és el que ens permet no obrir cap port.
data "aws_iam_instance_profile" "lab" {
  name = "LabInstanceProfile"
}

locals {
  ami_per_familia = {
    ubuntu    = data.aws_ami.ubuntu.id
    almalinux = data.aws_ami.almalinux.id
  }
}

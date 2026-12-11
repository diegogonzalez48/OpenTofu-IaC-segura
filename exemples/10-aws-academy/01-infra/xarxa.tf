resource "aws_vpc" "principal" {
  cidr_block           = var.cidr_vpc
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = { Name = "${var.prefix}-vpc" }
}

# CIS AWS: el grup de seguretat per defecte no ha de permetre cap trànsit.
# Declarar-lo sense regles les esborra totes.
resource "aws_default_security_group" "tancat" {
  vpc_id = aws_vpc.principal.id
  tags   = { Name = "${var.prefix}-sg-defecte-tancat" }
}

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.principal.id
  tags   = { Name = "${var.prefix}-igw" }
}

# Subxarxa pública: les instàncies necessiten sortida a internet per a les actualitzacions i per a SSM.
# Tenir IP pública NO vol dir estar exposat: l'entrada la decideix el grup de seguretat (cap port per defecte).
resource "aws_subnet" "publica" {
  vpc_id                  = aws_vpc.principal.id
  cidr_block              = cidrsubnet(var.cidr_vpc, 8, 1) # 10.60.1.0/24
  availability_zone       = data.aws_availability_zones.disponibles.names[0]
  map_public_ip_on_launch = true

  tags = { Name = "${var.prefix}-subxarxa-publica" }
}

resource "aws_route_table" "publica" {
  vpc_id = aws_vpc.principal.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = { Name = "${var.prefix}-rt-publica" }
}

resource "aws_route_table_association" "publica" {
  subnet_id      = aws_subnet.publica.id
  route_table_id = aws_route_table.publica.id
}

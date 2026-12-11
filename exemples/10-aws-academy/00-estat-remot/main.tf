# 10 · AWS Academy — pas 0: bucket S3 per a l'estat remot
# S'executa UNA vegada amb estat local. Després, 01-infra desa el seu estat en aquest bucket.

terraform {
  required_version = ">= 1.11.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.75"
    }
  }
}

variable "regio" {
  description = "Regió del Learner Lab (només us-east-1 o us-west-2)."
  type        = string
  default     = "us-east-1"

  validation {
    condition     = contains(["us-east-1", "us-west-2"], var.regio)
    error_message = "El Learner Lab només permet us-east-1 i us-west-2."
  }
}

variable "prefix" {
  description = "Prefix curt per als noms (p. ex. les teves inicials)."
  type        = string
  default     = "asix2"

  validation {
    condition     = can(regex("^[a-z0-9-]{3,20}$", var.prefix))
    error_message = "Prefix: 3-20 caràcters en minúscules, xifres o guions."
  }
}

provider "aws" {
  region = var.regio

  default_tags {
    tags = {
      Projecte  = "opentofu-segur"
      Gestionat = "opentofu"
    }
  }
}

data "aws_caller_identity" "actual" {}

resource "aws_s3_bucket" "estat" {
  # El nom inclou l'ID del compte: els noms de bucket són únics a tot AWS.
  bucket = "${var.prefix}-tofu-estat-${data.aws_caller_identity.actual.account_id}"

  # Al laboratori deixem esborrar el bucket encara que tingui versions. A producció: false.
  force_destroy = true
}

# Versions: si l'estat es corromp o s'esborra, es pot recuperar una versió anterior.
resource "aws_s3_bucket_versioning" "estat" {
  bucket = aws_s3_bucket.estat.id
  versioning_configuration {
    status = "Enabled"
  }
}

# Xifratge en repòs per defecte.
resource "aws_s3_bucket_server_side_encryption_configuration" "estat" {
  bucket = aws_s3_bucket.estat.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# Cap accés públic, mai.
resource "aws_s3_bucket_public_access_block" "estat" {
  bucket                  = aws_s3_bucket.estat.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# Només connexions xifrades (TLS); es rebutja qualsevol petició per HTTP.
data "aws_iam_policy_document" "nomes_tls" {
  statement {
    sid     = "NomesTLS"
    effect  = "Deny"
    actions = ["s3:*"]
    resources = [
      aws_s3_bucket.estat.arn,
      "${aws_s3_bucket.estat.arn}/*",
    ]
    principals {
      type        = "*"
      identifiers = ["*"]
    }
    condition {
      test     = "Bool"
      variable = "aws:SecureTransport"
      values   = ["false"]
    }
  }
}

resource "aws_s3_bucket_policy" "estat" {
  bucket     = aws_s3_bucket.estat.id
  policy     = data.aws_iam_policy_document.nomes_tls.json
  depends_on = [aws_s3_bucket_public_access_block.estat]
}

output "bucket_estat" {
  description = "Copia aquest nom al fitxer backend.hcl de 01-infra."
  value       = aws_s3_bucket.estat.bucket
}

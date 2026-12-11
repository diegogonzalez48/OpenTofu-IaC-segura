terraform {
  required_version = ">= 1.11.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.75"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.7"
    }
  }

  # Estat remot a S3. Els valors concrets van a backend.hcl (vegeu backend.hcl.example):
  #   tofu init -backend-config=backend.hcl
  # use_lockfile = true fa el bloqueig amb un fitxer .tflock al mateix bucket (OpenTofu ≥ 1.10),
  # sense necessitat de DynamoDB.
  backend "s3" {}
}

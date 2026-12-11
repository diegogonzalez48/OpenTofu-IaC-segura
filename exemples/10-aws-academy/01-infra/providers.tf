# Credencials: NO van al codi. El Learner Lab les dona a «AWS Details → AWS CLI»
# i caduquen en acabar la sessió (4 h). Enganxa-les a ~/.aws/credentials o exporta-les:
#   AWS_ACCESS_KEY_ID, AWS_SECRET_ACCESS_KEY i AWS_SESSION_TOKEN
provider "aws" {
  region = var.regio

  default_tags {
    tags = {
      Projecte  = "opentofu-segur"
      Entorn    = "lab"
      Gestionat = "opentofu"
      Alumne    = var.prefix
    }
  }
}

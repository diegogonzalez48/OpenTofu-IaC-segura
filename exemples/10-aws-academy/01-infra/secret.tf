# Exemple d'atribut write-only (OpenTofu ≥ 1.11 i proveïdor AWS 6):
# la contrasenya es genera de manera efímera i s'envia a Secrets Manager
# SENSE quedar desada ni al pla ni a l'estat.

ephemeral "random_password" "bd" {
  count   = var.crea_secret ? 1 : 0
  length  = 24
  special = true
}

resource "aws_secretsmanager_secret" "bd" {
  count                   = var.crea_secret ? 1 : 0
  name_prefix             = "${var.prefix}-bd-"
  description             = "Contrasenya de la base de dades (creada per OpenTofu, no és a l'estat)"
  recovery_window_in_days = 0 # al laboratori, esborrat immediat
}

resource "aws_secretsmanager_secret_version" "bd" {
  count     = var.crea_secret ? 1 : 0
  secret_id = aws_secretsmanager_secret.bd[0].id

  secret_string_wo         = ephemeral.random_password.bd[0].result
  secret_string_wo_version = 1 # incrementa'l per forçar una rotació
}

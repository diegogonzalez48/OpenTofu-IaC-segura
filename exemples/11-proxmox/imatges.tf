# Proxmox baixa la imatge directament (no passa pel teu equip).
# Amb checksum, Proxmox comprova la integritat: si algú manipula la imatge, la descàrrega falla.
resource "proxmox_download_file" "imatge" {
  for_each = var.imatges

  node_name          = var.node
  datastore_id       = var.magatzem_imatges
  content_type       = "import"
  url                = each.value.url
  file_name          = each.value.fitxer
  checksum           = each.value.sha256
  checksum_algorithm = each.value.sha256 == null ? null : "sha256"
  overwrite          = false
}

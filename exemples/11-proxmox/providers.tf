# Autenticació amb un TOKEN d'API amb privilegis mínims (mai root@pam amb contrasenya).
# El token NO va al codi:
#   export PROXMOX_VE_API_TOKEN='tofu@pve!iac=xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx'
provider "proxmox" {
  endpoint = var.pve_endpoint

  # Verifica el certificat TLS del servidor. Al laboratori, millor instal·lar la CA interna
  # (step-ca o easy-rsa) al teu equip que posar-ho a true.
  insecure = var.pve_tls_insegur

  # Pujar fitxers «snippets» (cloud-init) necessita SSH al node.
  # Fem servir l'agent SSH: la clau privada no passa mai per OpenTofu.
  ssh {
    agent    = true
    username = var.pve_usuari_ssh
  }
}

# Annex A · Altres proveïdors

El que has après serveix per a qualsevol plataforma: només canvia el proveïdor. Aquí tens els més útils per
continuar, amb el control de seguretat principal de cadascun. Comprova sempre la versió vigent al
[registre d'OpenTofu](https://search.opentofu.org/).

## Docker (`kreuzwerker/docker`)

Ideal per practicar sense màquines virtuals. Exemple d'un contenidor nginx bastionat
(`exemples/20-annex-docker`):

```hcl title="exemples/20-annex-docker/main.tf"
--8<-- "20-annex-docker/main.tf"
```

🔒 Usuari no root, sistema de fitxers de només lectura, cap capacitat del nucli, `no-new-privileges`, port
lligat a 127.0.0.1 i límits de memòria i CPU. L'accés al socket de Docker equival a root a l'amfitrió:
protegeix-lo.

## KVM/libvirt (`dmacvicar/libvirt`)

Per a un amfitrió Linux amb KVM (per exemple, Ubuntu 26.04 amb `libvirt-daemon-system`). Fa servir les
mateixes imatges cloud i cloud-init que Proxmox:

```hcl
resource "libvirt_cloudinit_disk" "seed" {
  name      = "ubu01-seed.iso"
  user_data = module.cloud_init["ubu01"].user_data
}
```

🔒 Connecta't al dimoni local (`qemu:///system`) o per `qemu+ssh://` amb clau; mai per TCP sense TLS.

## Incus / LXD (`lxc/incus`)

Contenidors de sistema i màquines virtuals lleugeres. Bon complement de Proxmox per a laboratoris de molts
nodes.

🔒 Autenticació amb certificat de client o OIDC; projectes separats per alumne.

## Microsoft Azure (`hashicorp/azurerm`) — Azure for Students

Si el centre té **Azure for Students**, es poden reproduir els exemples d'AWS: xarxa virtual, NSG (l'equivalent
dels grups de seguretat) i màquines Ubuntu, AlmaLinux o Windows Server 2025.

🔒 Autenticació amb `az login` (credencials temporals); NSG sense entrada i accés amb **Azure Bastion** (és
l'equivalent de Session Manager); discs xifrats; *Trusted Launch* (Secure Boot + vTPM).

## Google Cloud (`hashicorp/google`)

🔒 Autenticació amb `gcloud auth application-default login` o federació d'identitats; **OS Login** i
**IAP** per entrar sense IP pública; *Shielded VM*.

## OpenStack (`terraform-provider-openstack/openstack`)

Núvols privats i alguns proveïdors europeus. Els conceptes (xarxes, grups de seguretat, imatges, cloud-init) són
els mateixos que a AWS.

🔒 Credencials d'aplicació (*application credentials*) amb rol limitat i data de caducitat.

## Kubernetes i Helm (`hashicorp/kubernetes`, `hashicorp/helm`)

Per desplegar aplicacions damunt d'un clúster (k3s, kubeadm…).

🔒 `kubeconfig` fora del repositori; espais de noms amb *Pod Security Admission* `restricted`; *NetworkPolicies*.

## OpenBao / Vault (`hashicorp/vault`)

Gestor de secrets. Permet que OpenTofu llegeixi secrets **efímers** en lloc de desar-los, i també fer servir
el motor *Transit* com a `key_provider "openbao"` per xifrar l'estat.

🔒 Tokens de vida curta; polítiques de mínim privilegi per camí.

## OPNsense (proveïdor comunitari `browningluke/opnsense`)

Permet gestionar regles de tallafocs, àlies i rutes d'OPNsense des del codi (útil per a C037). És
comunitari: llegeix-ne el codi i fixa la versió.

🔒 Clau i secret d'API d'un usuari amb privilegis limitats; HTTPS verificat.

## OpenTofu + Ansible

OpenTofu **crea** la infraestructura; Ansible **configura** el que hi ha a dins. La unió natural és generar
l'inventari d'Ansible amb OpenTofu (com a l'exemple `02-variables`) o fer servir l'inventari dinàmic d'AWS o
de Proxmox. cloud-init cobreix la primera arrencada; Ansible, la configuració contínua.

# 3.2 · Proxmox VE

!!! abstract "Objectius"
    - Connectar OpenTofu amb Proxmox VE 9 amb un **token d'API de mínim privilegi**.
    - Baixar imatges cloud oficials verificades i crear màquines **Ubuntu 26.04** i **AlmaLinux 10** amb
      cloud-init, UEFI i Secure Boot.
    - Protegir cada màquina amb el **tallafocs de Proxmox** a més del tallafocs intern.
    - Saber com s'integra **Windows Server 2025** (plantilla + clonació).

## El proveïdor `bpg/proxmox`

Hi ha dos proveïdors populars. Fem servir **`bpg/proxmox`** perquè és el més mantingut, suporta Proxmox VE 9 i
funciona amb OpenTofu. Està en versió 0.x i evoluciona ràpid:

- Des de la 0.99 molts recursos tenen un **nom curt** (`proxmox_download_file` en lloc de
  `proxmox_virtual_environment_download_file`). Els noms antics continuen funcionant amb un avís.
- El recurs de màquines clàssic `proxmox_virtual_environment_vm` és el que fem servir: és el més documentat.

## Pas 1 · Preparar Proxmox (una sola vegada, com a administrador)

### Un rol, un usuari i un token amb mínim privilegi

```bash
# Al node pve01, com a root
pveum role add TofuProv -privs "Datastore.Allocate Datastore.AllocateSpace Datastore.AllocateTemplate \
  Datastore.Audit Pool.Audit Sys.Audit Sys.Modify SDN.Use \
  VM.Allocate VM.Audit VM.Clone VM.Config.CDROM VM.Config.Cloudinit VM.Config.CPU VM.Config.Disk \
  VM.Config.HWType VM.Config.Memory VM.Config.Network VM.Config.Options VM.Migrate VM.PowerMgmt \
  VM.GuestAgent.Audit"

pveum user add tofu@pve --comment "OpenTofu (IaC)"
pveum aclmod / -user tofu@pve -role TofuProv

# Token amb separació de privilegis: té només els permisos que se li donen explícitament
pveum user token add tofu@pve iac --privsep 1 --expire $(date -d '+6 months' +%s)
pveum aclmod / -token 'tofu@pve!iac' -role TofuProv
```

!!! info "🔒 Seguretat · Per què un token i no root"
    - `root@pam` amb contrasenya ho pot tot, també esborrar el clúster. Un token amb `privsep` només té el
      que li dones i es pot **revocar** sense tocar cap usuari.
    - El token **caduca** (`--expire`): si es filtra i ningú se n'adona, deixa de funcionar sol.
    - A l'aula, millor donar l'ACL sobre un **pool** i un magatzem concrets (`/pool/asix2`,
      `/storage/local-lvm`) que sobre `/`.
    - Els noms dels privilegis canvien entre versions (PVE 9 va substituir `VM.Monitor` per privilegis
      `VM.GuestAgent.*`). Comprova'ls amb `pveum role list` si `role add` dona error.

### Magatzems

- `local`: activa els continguts **Import** (imatges qcow2) i **Snippets** (fitxers cloud-init):
  *Datacenter → Storage → local → Edit → Content*.
- `local-lvm`: discs de les màquines.

### Usuari SSH per als snippets

Pujar un fitxer cloud-init («snippet») no es pot fer per l'API: el proveïdor ho fa per SSH. Crea un usuari
sense privilegis que només pugui escriure a la carpeta de snippets:

```bash
useradd -m -s /bin/bash tofu
install -d -o root -g tofu -m 2775 /var/lib/vz/snippets
install -d -m 700 -o tofu -g tofu /home/tofu/.ssh
# afegeix la teva clau pública a /home/tofu/.ssh/authorized_keys
```

### Certificat TLS

L'API escolta a `https://192.168.150.10:8006/`. Millor que desactivar la verificació és **instal·lar la CA
interna del curs** (step-ca o easy-rsa, la mateixa de C037) al teu equip. El proveïdor verifica el certificat
per defecte (`insecure = false`).

## Pas 2 · El codi

=== "versions.tf"

    ```hcl
    --8<-- "11-proxmox/versions.tf"
    ```

=== "providers.tf"

    ```hcl
    --8<-- "11-proxmox/providers.tf"
    ```

=== "variables.tf"

    ```hcl
    --8<-- "11-proxmox/variables.tf"
    ```

=== "imatges.tf"

    ```hcl
    --8<-- "11-proxmox/imatges.tf"
    ```

=== "cloud-init.tf"

    ```hcl
    --8<-- "11-proxmox/cloud-init.tf"
    ```

=== "vm.tf"

    ```hcl
    --8<-- "11-proxmox/vm.tf"
    ```

=== "tallafocs.tf"

    ```hcl
    --8<-- "11-proxmox/tallafocs.tf"
    ```

=== "windows.tf"

    ```hcl
    --8<-- "11-proxmox/windows.tf"
    ```

## Pas 3 · Executar

```bash
cd exemples/11-proxmox
cp terraform.tfvars.example terraform.tfvars        # la teva clau pública
read -rs PROXMOX_VE_API_TOKEN && export PROXMOX_VE_API_TOKEN   # tofu@pve!iac=uuid
eval "$(ssh-agent)" && ssh-add                      # per pujar els snippets
tofu init
tofu plan -out=pve.tfplan
tofu apply pve.tfplan
ssh admin@10.10.10.22
```

## Les decisions de seguretat

| Decisió | Per què |
| --- | --- |
| Token amb `privsep`, rol propi i caducitat | Mínim privilegi i revocació fàcil |
| Token per variable d'entorn; SSH per l'agent | Cap secret al codi ni a l'estat |
| Verificació TLS activa | Evita un atac d'intermediari contra l'API |
| Imatges baixades per HTTPS amb `checksum` | Integritat de la imatge base |
| AlmaLinux **x86_64_v2** i CPU `x86-64-v2-AES` | Arrenca als Opteron del servidor i manté AES-NI |
| UEFI + **Secure Boot** (`pre_enrolled_keys`) | Només s'executen carregadors i nuclis signats |
| cloud-init bastionat (mòdul comú) | SSH només amb clau, actualitzacions automàtiques, `ufw`/`firewalld` |
| Tallafocs de Proxmox amb `input_policy = DROP` | Segona capa fora de la VM; continua activa si la VM és compromesa |
| `macfilter` | La VM no pot falsejar la seva MAC |

## Windows Server 2025 a Proxmox

No hi ha imatge cloud oficial de Windows, així que el flux és:

1. Instal·lar Windows Server 2025 en una VM amb els **drivers VirtIO** (ISO `virtio-win`), el **QEMU guest
   agent** i **cloudbase-init** (l'equivalent de cloud-init per a Windows).
2. Aplicar el bastionament base (o la GPO de C037) i executar **sysprep** `/generalize /oobe /shutdown`.
3. Convertir-la en plantilla (*Convert to template*), amb VMID 9025 per exemple.
4. Clonar-la amb OpenTofu (`windows.tf`, `crea_windows = true`). Cada clon és un Windows nou amb SID propi.

La màquina porta **TPM 2.0 virtual** i Secure Boot, que són requisits de les funcions de seguretat de Windows
(BitLocker, VBS, Credential Guard).

## Exercicis

1. Copia la suma sha256 de la imatge d'Ubuntu del fitxer `SHA256SUMS` oficial a `terraform.tfvars` i aplica.
   Després canvia'n un caràcter: què fa Proxmox?
2. Afegeix una tercera màquina `bastio01` (AlmaLinux, 10.10.10.30) i obre-li només el port 22 des de
   `192.168.150.0/24`. Quantes línies has hagut de canviar?
3. Activa `ipfilter` creant abans l'IPSet `ipfilter-net0` de cada VM (recurs
   `proxmox_virtual_environment_firewall_ipset`). Prova de canviar la IP dins la VM: què passa?
4. Restringeix l'ACL del token a un pool i a un sol magatzem. Comprova que OpenTofu continua funcionant.
5. Desactiva `ufw` dins d'`ubu01` i comprova que el tallafocs de Proxmox continua bloquejant un port
   no permès (p. ex. amb `nc -l 8080` i una prova des d'un altre equip).

## Autoavaluació

??? question "Què vol dir `--privsep 1` en un token de Proxmox?"
    Que el token no hereta automàticament tots els permisos de l'usuari: només té els que se li assignen amb
    `aclmod -token`. Així pots tenir un usuari amb més permisos i un token més limitat.

??? question "Per què posem el tallafocs a Proxmox si la VM ja té ufw o firewalld?"
    Defensa en profunditat. Si un atacant aconsegueix root a la VM pot desactivar el seu tallafocs, però no
    el de l'hipervisor.

??? question "Per què fem servir la imatge x86_64_v2 d'AlmaLinux 10 al laboratori?"
    Perquè la imatge x86_64 estàndard d'AlmaLinux 10 (com RHEL 10) necessita CPU x86-64-v3, i els Opteron del
    servidor del laboratori només arriben a v2.

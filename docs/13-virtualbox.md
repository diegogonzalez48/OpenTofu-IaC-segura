# 3.3 · VirtualBox

!!! abstract "Objectius"
    - Entendre per què VirtualBox no té un proveïdor fiable i com resoldre-ho de manera segura.
    - Crear màquines **Ubuntu 26.04** i **AlmaLinux 10** a VirtualBox 7.2 des d'OpenTofu, amb cloud-init.
    - Aplicar bones pràctiques en l'execució d'ordres locals (`local-exec`): **sense injecció d'ordres**.

## La situació (sigues crític amb les eines)

El proveïdor comunitari `terra-farm/virtualbox` **no té manteniment actiu** (busca persones que el
mantinguin i fa temps que no publica versions). Fer servir un proveïdor abandonat amb accés al teu equip és
un risc de cadena de subministrament ([2.2](08-cadena.md)).

L'alternativa que fem servir és l'**eina oficial d'Oracle, `VBoxManage`**, cridada des d'OpenTofu amb
`terraform_data` i provisionadors `local-exec`. OpenTofu continua portant l'inventari a l'estat, recrea la
màquina si canvia la configuració i l'esborra amb `tofu destroy`.

| Opció | Avantatge | Inconvenient |
| --- | --- | --- |
| `terraform_data` + `VBoxManage` (**la que fem servir**) | Eina oficial, sense dependències de tercers | OpenTofu no detecta canvis fets a mà dins de VirtualBox |
| Proveïdor `terra-farm/virtualbox` | Recursos «natius» | Sense manteniment; només imatges Vagrant |
| Vagrant | Molt popular per a entorns locals | Llicència BSL des del 2023; és una altra eina |
| **Proxmox** ([3.2](12-proxmox.md)) | API completa i proveïdor mantingut | Cal un servidor |

!!! tip "Quan fer servir cada plataforma"
    VirtualBox és ideal per practicar al teu portàtil sense xarxa del centre. Per a laboratoris compartits o
    entorns de diverses màquines, Proxmox és millor opció.

## Requisits a l'amfitrió (Ubuntu 26.04)

```bash
sudo apt-get install -y virtualbox qemu-utils xorriso    # o VirtualBox 7.2 del repositori d'Oracle
VBoxManage --version
```

- `qemu-img` converteix les imatges cloud (qcow2) al format de VirtualBox (VDI).
- `xorriso` crea el CD «NoCloud» que llegeix cloud-init.

!!! note "Amfitrions Windows"
    Els guions són Bash. En un amfitrió Windows es poden executar des de **Git Bash** si `VBoxManage.exe`,
    `qemu-img.exe` i `xorriso` són al `PATH`, però és més senzill fer servir un amfitrió Linux o Proxmox.

## Com funciona

```text
 tofu apply
   ├─ mòdul cloud-init-segur ─► local_file: seed/user-data, seed/meta-data
   ├─ terraform_data.imatge ──► descarrega-imatge.sh  (HTTPS + verificació sha256)
   └─ terraform_data.vm ──────► crea-vm.sh
                                  qemu-img convert → VDI · xorriso → seed.iso (CIDATA)
                                  VBoxManage createvm / modifyvm / storageattach / startvm
 tofu destroy
   └─ terraform_data.vm (when = destroy) ─► destrueix-vm.sh (poweroff + unregistervm --delete)
```

=== "main.tf"

    ```hcl
    --8<-- "12-virtualbox/main.tf"
    ```

=== "variables.tf"

    ```hcl
    --8<-- "12-virtualbox/variables.tf"
    ```

=== "descarrega-imatge.sh"

    ```bash
    --8<-- "12-virtualbox/scripts/descarrega-imatge.sh"
    ```

=== "crea-vm.sh"

    ```bash
    --8<-- "12-virtualbox/scripts/crea-vm.sh"
    ```

=== "destrueix-vm.sh"

    ```bash
    --8<-- "12-virtualbox/scripts/destrueix-vm.sh"
    ```

## Executar

```bash
cd exemples/12-virtualbox
cp terraform.tfvars.example terraform.tfvars
# Omple la teva clau pública i les sumes sha256 oficials:
#   curl -s https://cloud-images.ubuntu.com/resolute/current/SHA256SUMS | grep server-cloudimg-amd64.img
tofu init
tofu apply
ssh -p 2222 admin@127.0.0.1      # ubu01
ssh -p 2223 admin@127.0.0.1      # alma01
tofu destroy
```

Si una màquina no respon, mira el registre de la consola sèrie: `~/VirtualBox VMs/opentofu/<nom>/consola.log`.

## Les decisions de seguretat

| Decisió | Per què |
| --- | --- |
| Valors als guions per **variables d'entorn** | Res s'interpola dins l'ordre: no hi ha injecció d'ordres possible |
| `set -euo pipefail` i `${VAR:?}` | El guió s'atura davant de qualsevol error o variable buida (mai un `rm` sobre `/`) |
| Validació dels noms de màquina a OpenTofu | Segona barrera contra valors estranys |
| Descàrrega `--proto '=https'` i sha256 **obligatòria** | La imatge no es fa servir si no és la que publica el projecte |
| Reenviament SSH lligat a **127.0.0.1** | La màquina no s'exposa a la xarxa de l'aula |
| Sense àudio, USB, porta-retalls ni arrossegar | Menys superfície d'atac entre amfitrió i convidat |
| Fitxers seed amb permisos `0600` | El `user-data` conté la configuració de la màquina |
| cloud-init bastionat (mòdul comú) | La mateixa línia base que a AWS i Proxmox |

## Windows a VirtualBox

Per a Windows 11 o Windows Server 2025, VirtualBox té instal·lació desatesa a partir de la ISO oficial:

```bash
VBoxManage createvm --name ws2025 --ostype Windows2025_64 --register
VBoxManage modifyvm ws2025 --firmware efi --tpm-type 2.0 --memory 4096 --cpus 2
VBoxManage unattended install ws2025 --iso=Windows_Server_2025.iso \
  --user=admin --password-file=contrasenya.txt --install-additions --start-vm=headless
```

Fixa't en `--password-file`: la contrasenya no apareix a la línia d'ordres (ni a `ps` ni a l'historial). Es pot
encapsular en un `terraform_data` com els exemples Linux.

## Exercicis

1. Desplega `ubu01`, entra-hi i comprova `sudo ufw status verbose`. Des de l'amfitrió, comprova amb
   `ss -tlnp | grep 2222` que el port només escolta a 127.0.0.1.
2. Canvia la memòria d'`alma01` a 4096 i fes `tofu plan`. Per què proposa **substituir** la màquina?
3. Prova de posar un nom de màquina `test;id` al mapa `servidors`. Qui t'atura primer, OpenTofu o el guió?
4. Repte: afegeix una segona targeta de xarxa en mode xarxa interna (`--nic2 intnet --intnet2 lan`) per
   reproduir la topologia de 0378.

## Autoavaluació

??? question "Per què passem els valors als guions amb `environment` i no dins de `command`?"
    Perquè dins de `command` el valor formaria part del text que interpreta la shell: un valor amb `;` o
    `$(...)` executaria ordres. Com a variable d'entorn, és només una dada.

??? question "Per què el provisionador de destrucció fa servir `self.input`?"
    Perquè quan s'executa en destruir, les variables i els altres recursos ja poden no existir. OpenTofu només
    deixa llegir `self`, i per això desem a `input` el que caldrà.

??? question "Quin inconvenient té aquest enfocament respecte a un proveïdor complet?"
    OpenTofu no consulta VirtualBox: si algú canvia o esborra la màquina a mà, `tofu plan` no ho detecta.

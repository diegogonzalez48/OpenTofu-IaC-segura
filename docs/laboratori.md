# Laboratori i versions

## Què necessites

| Per a… | Necessites | Pàgina |
| --- | --- | --- |
| Bloc 1 i 2 | Un equip amb Ubuntu 26.04, AlmaLinux 10 o Windows 11 / Server 2025, OpenTofu i Git | [1.2](02-installacio.md) |
| AWS | Accés a un curs **AWS Academy Learner Lab** (el professorat t'hi convida) i l'AWS CLI | [3.1](11-aws-academy.md) |
| Proxmox | Un node o clúster Proxmox VE 9 (al laboratori: `pve01`, 192.168.150.10) i un token d'API | [3.2](12-proxmox.md) |
| VirtualBox | VirtualBox 7.2 en un amfitrió Ubuntu 26.04, amb `qemu-utils` i `xorriso` | [3.3](13-virtualbox.md) |

Un editor amb ressaltat d'HCL ajuda molt: **VS Code** o **VSCodium** amb l'extensió oficial *OpenTofu*
(`opentofu.vscode-opentofu`).

## Versions de referència (desembre de 2026)

Fem servir sempre versions amb suport. Quan una versió deixa de tenir pegats de seguretat, s'actualitza el web.

| Component | Versió | Suport |
| --- | --- | --- |
| OpenTofu | **1.13.x** (1.13.11) | pegats fins a l'agost de 2027; es mantenen les tres darreres menors (1.11, 1.12, 1.13) |
| Ubuntu Server | **26.04 LTS** «Resolute Raccoon» | suport estàndard fins al 2031 |
| AlmaLinux | **10** (10.3) | fins al 2035 |
| Windows Server | **2025** | LTSC (suport ampliat fins al 2034) |
| Proxmox VE | **9.x** (laboratori: 9.3) | basat en Debian 13 |
| VirtualBox | **7.2.x** | branca estable actual |
| Proveïdor AWS (`hashicorp/aws`) | `~> 6.75` | branca 6 |
| Proveïdor Proxmox (`bpg/proxmox`) | `~> 0.125.2` | versió 0.x, molt activa |

!!! warning "Versions 0.x"
    Un proveïdor amb versió 0.x (com `bpg/proxmox`) pot introduir canvis incompatibles en qualsevol versió
    menor. Per això el fixem amb `~> 0.125.2` (accepta 0.125.3, però no 0.126.0).

## Normes del laboratori

!!! danger "Normes obligatòries"
    1. **Mai credencials al codi ni al repositori.** Ni claus d'AWS, ni tokens de Proxmox, ni contrasenyes.
       Si n'has pujat una per error, avisa: s'ha de **revocar**, no n'hi ha prou amb esborrar el *commit*.
    2. **Mai pugis l'estat** (`*.tfstate`) ni els fitxers `*.tfvars` reals. El `.gitignore` del repositori ja
       els exclou; comprova-ho amb `git status` abans de cada `commit`.
    3. **Llegeix sempre el `plan`** abans d'escriure `yes`. Fixa't sobretot en les línies `-` (destruir) i
       `-/+` (substituir).
    4. **AWS Academy té un crèdit limitat.** Fes `tofu destroy` en acabar cada sessió i atura el laboratori.
    5. **Proxmox és compartit.** Fes servir només els VMID, la VLAN i el magatzem que t'hagin assignat.
    6. **Res d'obrir serveis a tot internet** (`0.0.0.0/0`) llevat que l'exercici ho demani expressament.

## Convencions dels exemples

Els exemples fan servir l'organització fictícia del curs (domini `empresa.lab`):

| Element | Valor |
| --- | --- |
| Xarxa de servidors (Proxmox) | VLAN 10, 10.10.10.0/24, passarel·la .1, DNS dc01 .10 |
| Màquines | `dc01` (Windows Server 2025, .10), `alma01` (AlmaLinux 10, .21), `ubu01` (Ubuntu 26.04, .22) |
| VPC d'AWS | 10.60.0.0/16, subxarxa pública 10.60.1.0/24 |
| Usuari d'administració | `admin` (sense contrasenya, només clau SSH; mai `root`) |

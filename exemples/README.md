# Exemples

Cada carpeta és un projecte d'OpenTofu independent. Entra-hi i executa:

```bash
tofu init      # baixa els proveïdors i prepara la carpeta
tofu plan      # mostra què farà, sense tocar res
tofu apply     # ho fa (demana confirmació)
tofu destroy   # ho desfà tot
```

| Carpeta | Pàgina del web | Necessita |
| --- | --- | --- |
| `01-hola-tofu` | 1.3 El primer projecte | Res (només OpenTofu) |
| `02-variables` | 1.4 Variables, locals i sortides | Res |
| `03-estat-xifrat` | 1.5 L'estat i el seu xifratge | `TF_VAR_frase_estat` |
| `04-moduls` | 1.6 Mòduls, count i for_each | Una clau pública SSH |
| `05-secrets` | 2.1 Secrets | Res |
| `moduls/cloud-init-segur` | 1.6 i 2.3 (amb `tofu test`) | Res |
| `10-aws-academy` | 3.1 AWS Academy | Sessió activa del Learner Lab |
| `11-proxmox` | 3.2 Proxmox VE | Token d'API de Proxmox VE 9 |
| `12-virtualbox` | 3.3 VirtualBox | VirtualBox 7.2, `qemu-utils`, `xorriso` |
| `20-annex-docker` | Annex A | Docker Engine |

Els fitxers `*.tfvars.example` són plantilles: copia'ls sense `.example` i omple'ls. Els `*.tfvars`, l'estat
(`*.tfstate`) i la carpeta `.terraform/` no es pugen mai al repositori (vegeu el `.gitignore`).

El fitxer `.terraform.lock.hcl` que crea `tofu init` **sí que es puja** al teu repositori: fixa les versions i
les sumes dels proveïdors (pàgina 2.2).

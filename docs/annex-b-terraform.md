# Annex B · OpenTofu i Terraform

## Història breu

| Data | Fet |
| --- | --- |
| 2014 | HashiCorp publica Terraform amb llicència MPL 2.0 (codi obert) |
| Agost 2023 | Terraform passa a la llicència BSL 1.1 (ja no és codi obert segons l'OSI) |
| Setembre 2023 | Neix el *fork* OpenTF, que passa a dir-se **OpenTofu** i entra a la Linux Foundation |
| Gener 2024 | OpenTofu 1.6: primera versió estable |
| Abril 2024 | OpenTofu 1.7: **xifratge de l'estat** |
| 2025 | OpenTofu s'incorpora a la CNCF; 1.9 (`for_each` a proveïdors) i 1.10 (registre OCI, bloqueig S3 natiu) |
| 2026 | 1.11 (valors efímers i *write-only*), 1.12 i 1.13 |

## Què tenen en comú

- El llenguatge **HCL** i la majoria de blocs i funcions.
- Els **proveïdors**: el registre d'OpenTofu en replica els de l'ecosistema.
- El format de l'**estat** (fins a un cert punt; vegeu la migració).

## Diferències que importen per a la seguretat

| Funció | OpenTofu | Terraform (CLI) |
| --- | --- | --- |
| Xifratge de l'estat i dels plans | ✅ integrat (1.7+) | ❌ (depèn del backend o d'HCP Terraform) |
| `for_each` a la configuració de proveïdors | ✅ (1.9+) | Només amb Terraform Stacks |
| Bloqueig S3 sense DynamoDB | ✅ `use_lockfile` | ✅ en versions recents |
| Variables a `module source` i al backend (avaluació primerenca) | ✅ | ❌ |
| Registre OCI per a proveïdors i mòduls | ✅ (1.10+) | ❌ |
| Llicència | MPL 2.0, governança oberta | BSL 1.1 |

## Migrar de Terraform a OpenTofu

1. Fes una còpia de l'estat (`terraform state pull > copia.tfstate`).
2. Comprova la taula de compatibilitat de la [guia oficial de migració](https://opentofu.org/docs/intro/migration/)
   per a la teva versió de Terraform.
3. `tofu init` (els proveïdors es baixen del registre d'OpenTofu) i `tofu plan`: **no hi ha d'haver canvis**.
4. `tofu apply` per escriure l'estat amb OpenTofu. A partir d'aquí ja pots activar el xifratge.

Els fitxers `.tofu` tenen prioritat sobre els `.tf` amb el mateix nom: permeten mantenir codi específic
d'OpenTofu en un repositori compartit amb Terraform.

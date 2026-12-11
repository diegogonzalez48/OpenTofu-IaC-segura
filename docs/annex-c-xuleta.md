# Annex C · Xuleta de comandes

## Cicle bàsic

| Ordre | Per a què |
| --- | --- |
| `tofu init` | Preparar la carpeta (proveïdors, mòduls, backend) |
| `tofu init -upgrade` | Actualitzar proveïdors dins les restriccions (revisa el `.terraform.lock.hcl`) |
| `tofu init -backend-config=backend.hcl` | Backend amb valors des d'un fitxer |
| `tofu fmt -recursive` | Formatar tot el codi |
| `tofu validate` | Comprovar sintaxi i tipus |
| `tofu plan` | Veure què canviarà |
| `tofu plan -out=pla.tfplan` | Desar el pla per aplicar-lo exactament |
| `tofu apply pla.tfplan` | Aplicar un pla desat |
| `tofu apply -target=adreça` | Aplicar només un recurs (**només per a emergències**) |
| `tofu apply -replace=adreça` | Forçar la recreació d'un recurs |
| `tofu destroy` | Esborrar-ho tot |

## Inspecció

| Ordre | Per a què |
| --- | --- |
| `tofu output` / `tofu output -json` | Veure les sortides |
| `tofu console` | Provar expressions |
| `tofu show` | Mostrar l'estat o un pla |
| `tofu graph | dot -Tsvg > graf.svg` | Dibuixar les dependències |
| `tofu providers` | Proveïdors que fa servir la configuració |
| `tofu version` | Versió d'OpenTofu i dels proveïdors |

## Estat

| Ordre | Per a què |
| --- | --- |
| `tofu state list` | Recursos gestionats |
| `tofu state show adreça` | Atributs d'un recurs |
| `tofu state pull` | Bolcar l'estat (desxifrat!) per pantalla |
| `tofu plan -refresh-only` | Detectar derives |
| `tofu plan -detailed-exitcode` | 0 sense canvis, 1 error, 2 canvis |
| `tofu force-unlock ID` | Treure un bloqueig orfe (amb molta cura) |

## Proves i seguretat

| Ordre | Per a què |
| --- | --- |
| `tofu test` | Executar els fitxers `*.tftest.hcl` |
| `tofu providers lock -platform=…` | Afegir sumes per a altres sistemes |
| `tflint --recursive` | Linting |
| `trivy config .` | Males configuracions de seguretat |
| `checkov -d .` | Males configuracions de seguretat |
| `gitleaks git` | Secrets a l'historial de Git |

## Variables d'entorn útils

| Variable | Ús |
| --- | --- |
| `TF_VAR_nom` | Valor d'una variable |
| `TF_ENCRYPTION` | Configuració de xifratge de l'estat |
| `TF_LOG=INFO` / `TF_LOG_PATH` | Registre de depuració (compte: pot mostrar dades sensibles) |
| `TF_CLI_ARGS_plan="-lock-timeout=60s"` | Arguments per defecte d'una ordre |
| `TF_PLUGIN_CACHE_DIR` | Memòria cau compartida de proveïdors |
| `AWS_PROFILE`, `AWS_REGION` | Perfil i regió d'AWS |
| `PROXMOX_VE_API_TOKEN`, `PROXMOX_VE_ENDPOINT` | Credencials i URL de Proxmox |

## Expressions freqüents

```hcl
var.llista[0]                                  # element d'una llista
var.mapa["clau"]                               # element d'un mapa
lookup(var.mapa, "clau", "per-defecte")        # amb valor per defecte
[for x in var.llista : upper(x)]               # transformar una llista
{ for k, v in var.mapa : k => v.ip }           # transformar un mapa
[for k, v in var.mapa : k if v.so == "ubuntu"] # filtrar
var.crea ? 1 : 0                               # condicional (sovint amb count)
cidrsubnet("10.60.0.0/16", 8, 1)               # 10.60.1.0/24
cidrhost("10.10.10.0/24", 21)                  # 10.10.10.21
templatefile("fitxer.tftpl", { nom = "web" })  # plantilles
yamlencode(objecte) / jsonencode(objecte)      # generar YAML o JSON segur
```

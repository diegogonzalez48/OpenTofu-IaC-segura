# 2.1 · Secrets fora del codi i de l'estat

!!! abstract "Objectius"
    - Saber on poden acabar els secrets en un projecte d'OpenTofu (codi, pantalla, pla, estat, Git).
    - Passar credencials als proveïdors sense escriure-les enlloc.
    - Fer servir `sensitive`, valors **efímers** i atributs **write-only** (OpenTofu ≥ 1.11).
    - Evitar que un secret arribi a Git amb `.gitignore`, gitleaks i la protecció de GitHub.

## On es pot filtrar un secret

```text
 codi .tf ─► pantalla (plan/apply) ─► fitxer de pla ─► estat ─► repositori Git ─► registres de CI
    ❶              ❷                       ❸              ❹            ❺                 ❻
```

| Punt | Solució |
| --- | --- |
| ❶ Codi | Mai literals: variables d'entorn o gestor de secrets |
| ❷ Pantalla | `sensitive = true` a variables i sortides |
| ❸ Pla desat | Xifratge de plans (`encryption { plan { … } }`) |
| ❹ Estat | Xifratge de l'estat **i** valors efímers / *write-only* perquè ni tan sols hi arribin |
| ❺ Git | `.gitignore`, gitleaks abans del *commit*, *push protection* de GitHub |
| ❻ CI | Secrets del CI emmascarats, permisos mínims, sense `TF_LOG=DEBUG` en públic |

## Credencials dels proveïdors

Tots els proveïdors seriosos llegeixen les credencials de **variables d'entorn** o de fitxers de configuració
propis. El codi no les ha de contenir mai:

| Plataforma | Com |
| --- | --- |
| AWS Academy | `~/.aws/credentials` (perfil) o `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `AWS_SESSION_TOKEN` |
| Proxmox VE | `PROXMOX_VE_API_TOKEN='usuari@pve!token=uuid'` |
| Docker | Socket local o `DOCKER_HOST` amb TLS |

=== "Linux (bash)"

    ```bash
    # Llegeix el token sense que quedi a l'historial de la shell
    read -rs PROXMOX_VE_API_TOKEN && export PROXMOX_VE_API_TOKEN
    tofu plan
    unset PROXMOX_VE_API_TOKEN
    ```

=== "Windows (PowerShell)"

    ```powershell
    $s = Read-Host -AsSecureString "Token de Proxmox"
    $env:PROXMOX_VE_API_TOKEN = [Runtime.InteropServices.Marshal]::PtrToStringAuto(
      [Runtime.InteropServices.Marshal]::SecureStringToBSTR($s))
    tofu plan
    Remove-Item Env:PROXMOX_VE_API_TOKEN
    ```

## Tres nivells de protecció dins d'OpenTofu

```hcl title="exemples/05-secrets/main.tf"
--8<-- "05-secrets/main.tf"
```

| Mecanisme | S'amaga a la pantalla | Es desa al pla | Es desa a l'estat |
| --- | --- | --- | --- |
| `sensitive = true` | ✅ | ⚠️ sí | ⚠️ sí |
| Estat i pla xifrats | ✅ | 🔒 xifrat | 🔒 xifrat |
| `ephemeral` (variables, recursos, sortides de mòdul) | ✅ | ❌ **no** | ❌ **no** |
| Atribut *write-only* (`…_wo`) | ✅ | ❌ **no** | ❌ **no** |

Fes la prova:

```bash
cd exemples/05-secrets
tofu init && tofu apply
tofu output contrasenya            # (sensitive value)
tofu output -raw contrasenya       # …però així es mostra
tofu state pull | grep -A2 '"result"'   # i a l'estat hi és en clar
```

### Valors efímers i atributs *write-only*

Un valor **efímer** existeix només mentre OpenTofu s'executa. Un atribut ***write-only*** és un argument que
el proveïdor envia a l'API però **no desa mai a l'estat**. Junts permeten, per exemple, crear una contrasenya i
guardar-la a AWS Secrets Manager sense que passi per l'estat (`exemples/10-aws-academy/01-infra/secret.tf`):

```hcl title="exemples/10-aws-academy/01-infra/secret.tf"
--8<-- "10-aws-academy/01-infra/secret.tf"
```

Com que OpenTofu no recorda el valor, no pot saber si ha canviat: per això els atributs *write-only* van
acompanyats d'un número de versió (`secret_string_wo_version`). Quan el canvies, OpenTofu torna a enviar el
secret (rotació).

## Que no arribi a Git

1. **`.gitignore`** des del primer *commit* (el del repositori exclou `*.tfstate`, `*.tfvars`, `.terraform/`,
   claus i `.env`).
2. **gitleaks** abans de cada *commit*, amb [pre-commit](https://pre-commit.com/):

    ```yaml title=".pre-commit-config.yaml"
    repos:
      - repo: https://github.com/gitleaks/gitleaks
        rev: v8.30.1   # fixa una versió concreta i actualitza-la
        hooks:
          - id: gitleaks
      - repo: https://github.com/tofuutils/pre-commit-opentofu
        rev: v2.4.2
        hooks:
          - id: tofu_fmt
          - id: tofu_validate
    ```

    ```bash
    pipx install pre-commit && pre-commit install
    ```

3. **GitHub**: *Settings → Advanced Security → Secret scanning* i ***Push protection*** activats. GitHub
   bloqueja el `push` si detecta una clau d'AWS o un token conegut.

!!! danger "Si un secret ja s'ha pujat"
    1. **Revoca'l immediatament** (a AWS Academy: *Reset* del laboratori; a Proxmox: esborra el token).
    2. Crea'n un de nou.
    3. Netejar l'historial (`git filter-repo`) és opcional i no substitueix la revocació: algú ja pot tenir
       una còpia.

## Exercicis

1. Executa l'exemple 05 i localitza la contrasenya a l'estat. Afegeix-hi el bloc `encryption` de la pàgina 1.5
   i torna-ho a comprovar.
2. Fes que `tofu output -raw contrasenya` deixi de funcionar canviant el recurs per un d'efímer. Quin error
   dona OpenTofu si intentes posar el valor efímer en una sortida normal? Per què?
3. Instal·la pre-commit amb gitleaks en una còpia del repositori i intenta fer *commit* d'un fitxer amb
   `aws_secret_access_key = …`. Què passa?

## Autoavaluació

??? question "`sensitive = true` és suficient per protegir una contrasenya?"
    No. Només l'amaga de la pantalla. Continua desada al pla i a l'estat. Cal xifrar-los o, millor, evitar
    que hi arribi amb valors efímers i atributs *write-only*.

??? question "Per què un atribut write-only necessita un camp de versió?"
    Perquè OpenTofu no desa el valor i no el pot comparar. El número de versió és l'única manera de dir-li
    «envia'l de nou».

??? question "Has pujat una clau d'API a GitHub i l'has esborrat amb un commit nou. Està resolt?"
    No. Continua a l'historial i en còpies (forks, caché). Cal revocar-la i crear-ne una de nova.

# 2.2 · Cadena de subministrament

!!! abstract "Objectius"
    - Identificar tot el codi de tercers que s'executa quan fas `tofu apply`.
    - Fixar i verificar versions de proveïdors, mòduls i imatges.
    - Fer servir correctament el fitxer `.terraform.lock.hcl`.

## Qui s'executa amb les teves credencials?

```text
  tofu (binari) ──► proveïdors (binaris de tercers!) ──► mòduls (codi de tercers) ──► imatges (AMI, qcow2)
       │                    │                                   │                         │
   verificat a 1.2     .terraform.lock.hcl               versió / commit fixat       propietari + sha256
```

Un proveïdor és un **programa** que s'executa al teu equip amb accés a les variables d'entorn (és a dir, a
les teves credencials). Un mòdul pot contenir un `local-exec` que executi qualsevol ordre. Una imatge
manipulada pot portar una porta del darrere. Cada baula s'ha de controlar.

## 1. Proveïdors: restriccions de versió

| Restricció | Significat | Quan |
| --- | --- | --- |
| `= 6.75.0` | Exactament aquesta | Reproducibilitat estricta |
| `~> 6.75` | ≥ 6.75 i < 7.0 | Proveïdors estables (1.x o superior) |
| `~> 0.125.2` | ≥ 0.125.2 i < 0.126.0 | Proveïdors 0.x (com `bpg/proxmox`) |
| `>= 6.0` | Qualsevol futura, també la 7, 8… | **Evita-ho** |

## 2. El fitxer de bloqueig `.terraform.lock.hcl`

`tofu init` el crea amb la **versió exacta** i les **sumes (hashes)** de cada proveïdor:

```hcl
provider "registry.opentofu.org/hashicorp/aws" {
  version     = "6.75.0"
  constraints = "~> 6.75"
  hashes = [
    "h1:…",
    "zh:…",
  ]
}
```

- **Puja'l al repositori.** Així tothom (i el CI) fa servir exactament els mateixos binaris.
- Si algú substitueix un proveïdor per un de manipulat, la suma no coincideix i `tofu init` s'atura.
- Per actualitzar a propòsit: `tofu init -upgrade`, revisa el *diff* del fitxer i fes *commit*.
- Equip amb sistemes diferents? Afegeix les sumes de totes les plataformes:

```bash
tofu providers lock -platform=linux_amd64 -platform=windows_amd64 -platform=darwin_arm64
```

Els proveïdors del registre d'OpenTofu estan signats amb GPG i `tofu init` en verifica la signatura.

## 3. Mòduls

- Del registre: `version = "~> 6.0"` (mai sense versió).
- De Git: fixa per **hash de commit** (`?ref=<sha>`), no per branca.
- **Llegeix el codi** abans d'adoptar-lo. Busca `local-exec`, `remote-exec`, `external`, `http` i URLs
  estranyes.
- Prefereix mòduls mantinguts, amb llicència clara i activitat recent.

## 4. Imatges de sistema

| Plataforma | Control |
| --- | --- |
| AWS | `data "aws_ami"` amb `owners` fixat al propietari oficial (Canonical `099720109477`, AlmaLinux `764336703387`, `amazon`) |
| Proxmox | `proxmox_download_file` amb `checksum` sha256 copiat del fitxer oficial |
| VirtualBox | El guió de descàrrega es nega a continuar si la sha256 no coincideix |

!!! warning "AMIs amb el mateix nom"
    Qualsevol compte d'AWS pot publicar una AMI anomenada `ubuntu/images/…`. Sense el filtre `owners`,
    `most_recent = true` podria triar la d'un atacant.

## 5. Mantenir-ho al dia

Fixar versions no vol dir congelar-les: les versions velles acumulen vulnerabilitats. Aquest repositori té
**Dependabot** configurat (`.github/dependabot.yml`) per obrir *pull requests* quan surten versions noves de
proveïdors i *actions*, amb 7 dies d'espera (*cooldown*) per no adoptar una versió compromesa el primer dia.
Renovate és una alternativa equivalent.

!!! info "🔒 Seguretat · Resum"
    Fixa → verifica → revisa → actualitza de manera controlada. És la mateixa idea de SLSA i de les
    recomanacions de l'OpenSSF per a qualsevol programari.

## Exercicis

1. Obre `.terraform.lock.hcl` de l'exemple 01. Quantes sumes hi ha per proveïdor? Executa
   `tofu providers lock -platform=windows_amd64` i compara.
2. Canvia la restricció de `random` a `= 3.6.0` i executa `tofu init`. Què passa amb el fitxer de bloqueig?
   I amb `tofu init -upgrade`?
3. A `10-aws-academy/01-infra/dades.tf`, treu la línia `owners` de l'AMI d'Ubuntu i executa `tofu plan`.
   Per què és perillós encara que funcioni?

## Autoavaluació

??? question "S'ha de pujar `.terraform.lock.hcl` a Git? I `.terraform/`?"
    El fitxer de bloqueig **sí** (fixa versions i sumes). La carpeta `.terraform/` **no** (són binaris baixats
    i es regeneren amb `tofu init`).

??? question "Per què `~> 0.125.2` i no `~> 0.125` per al proveïdor de Proxmox?"
    `~> 0.125` permetria 0.126, 0.127… i en versions 0.x qualsevol menor pot trencar compatibilitat.
    `~> 0.125.2` només accepta pegats de la 0.125.

??? question "Què protegeix el filtre `owners` en un `data \"aws_ami\"`?"
    Que la imatge sigui de l'editor oficial i no d'un tercer que n'ha publicat una amb el mateix nom.

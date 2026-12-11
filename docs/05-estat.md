# 1.5 · L'estat i el seu xifratge

!!! abstract "Objectius"
    - Entendre què guarda l'estat i per què és **informació confidencial**.
    - Protegir l'estat local amb el xifratge integrat d'OpenTofu (estat i plans).
    - Conèixer l'estat remot, el bloqueig i les ordres `tofu state`.

## Què és l'estat

L'estat (`terraform.tfstate`) és un fitxer JSON on OpenTofu anota **cada recurs que ha creat**: el seu
identificador real (p. ex. `i-0abc123` a AWS o el VMID 121 a Proxmox) i **tots els seus atributs**. Sense
l'estat, OpenTofu no sabria que el servidor `web` del codi és la instància `i-0abc123` i en crearia un altre.

```text
 codi:   resource "aws_instance" "web"  ───┐
                                            ├── estat: aws_instance.web = i-0abc123, ip 10.60.1.15…
 AWS:    instància i-0abc123  ─────────────┘
```

## Per què és confidencial

Fes la prova amb l'exemple `05-secrets` (pàgina 2.1) o amb aquest:

```bash
cd exemples/03-estat-xifrat
# Treu temporalment el bloc encryption { … } i aplica:
tofu apply
grep -A1 '"result"' terraform.tfstate
```

La contrasenya generada surt **en clar**. L'estat també conté IP internes, noms de buckets, identificadors de
claus… Qui té l'estat té un mapa detallat de la teva infraestructura.

| Risc | Exemple |
| --- | --- |
| Filtració de secrets | Contrasenyes de bases de dades, claus privades, tokens |
| Reconeixement | Un atacant coneix totes les IP, ports i noms interns |
| Manipulació | Algú edita l'estat i OpenTofu esborra o substitueix recursos |
| Pèrdua | Sense estat, OpenTofu «oblida» què gestiona |

## Xifratge de l'estat (OpenTofu ≥ 1.7)

OpenTofu pot xifrar l'estat i els plans **abans** d'escriure'ls al disc o al backend. Terraform no ho fa: és
una de les diferències més importants.

```hcl title="exemples/03-estat-xifrat/main.tf"
--8<-- "03-estat-xifrat/main.tf"
```

Es llegeix en tres passos:

1. **`key_provider`**: d'on surt la clau. `pbkdf2` la deriva d'una frase de pas (mínim 16 caràcters). En
   entorns reals es fa servir un gestor de claus: `aws_kms`, `gcp_kms`, `azure_vault` o `openbao`.
2. **`method`**: com es xifra. `aes_gcm` és xifratge autenticat: si algú modifica un byte, el desxifratge
   falla en lloc de llegir dades corruptes.
3. **`state` / `plan`**: què es xifra. `enforced = true` impedeix escriure en clar per error.

```bash
export TF_VAR_frase_estat='una-frase-llarga-i-secreta-2026'
tofu init
tofu apply
head -c 300 terraform.tfstate   # ara és un JSON amb "encrypted_data": illegible
tofu state list                 # OpenTofu sí que el llegeix (té la frase)
```

!!! warning "Si perds la frase, perds l'estat"
    No hi ha cap porta del darrere. Desa la frase en un gestor de contrasenyes (KeePassXC, Bitwarden…).
    I **no canviïs el nom** d'un `key_provider` o `method` un cop hi ha dades xifrades: el desxifratge
    deixaria de funcionar (llevat que configuris un `fallback`).

### Migrar un estat que ja existeix en clar

1. Afegeix el bloc `encryption` amb `enforced = true` comentat i activa el `fallback` cap a
   `method.unencrypted.migracio`.
2. `tofu apply` → llegeix en clar, escriu xifrat.
3. Treu el `fallback` i torna a posar `enforced = true`.

### Configuració per variable d'entorn

També es pot passar tota la configuració de xifratge amb la variable d'entorn `TF_ENCRYPTION` (mateix
contingut que el bloc, sense el `terraform { }` de fora). És útil a CI/CD perquè el codi no depèn de la clau.

## Estat remot i bloqueig

Treballant en equip, l'estat no pot viure al portàtil d'una persona. Es desa en un **backend** remot:

| Backend | Quan |
| --- | --- |
| `s3` | AWS (l'usarem a [3.1](11-aws-academy.md)) i compatibles S3 (MinIO, Ceph) |
| `http` | GitLab i altres serveis que el suporten |
| `pg` | Una base de dades PostgreSQL |
| `local` | Per defecte; només per aprendre o per a una sola persona |

El **bloqueig** (*locking*) impedeix que dues persones facin `apply` alhora i corrompin l'estat. Des de
la 1.10, el backend `s3` d'OpenTofu el fa amb un fitxer `.tflock` al mateix bucket (`use_lockfile = true`),
sense necessitat de DynamoDB.

## Ordres per treballar amb l'estat

| Ordre | Ús |
| --- | --- |
| `tofu state list` | Llista els recursos gestionats |
| `tofu state show <adreça>` | Mostra els atributs d'un recurs |
| `tofu state mv` / bloc `moved {}` | Canvia el nom d'un recurs sense recrear-lo |
| `tofu state rm` / bloc `removed {}` | Deixa de gestionar un recurs sense destruir-lo |
| `tofu import` / bloc `import {}` | Adopta un recurs creat a mà |
| `tofu plan -refresh-only` | Mostra derives entre l'estat i la realitat |

Preferim els **blocs** (`moved`, `removed`, `import`) a les ordres: queden al codi, es revisen en un *pull
request* i s'apliquen amb el `plan` habitual.

!!! info "🔒 Seguretat · Resum"
    - Xifra **sempre** l'estat i els plans (OpenTofu ho fa de sèrie).
    - Estat remot amb **xifratge en repòs, versions, accés privat i TLS obligatori** (ho fem a 3.1).
    - Accés a l'estat només per a qui l'ha d'aplicar (mínim privilegi).
    - Mai editis l'estat a mà; fes servir els blocs `moved`, `removed` i `import`.

## Exercicis

1. Aplica l'exemple sense xifratge, mira la contrasenya a l'estat i després migra'l a xifrat amb el
   `fallback`. Comprova amb `head` que ja no es llegeix.
2. Canvia el nom del recurs `random_password.bd` a `random_password.base_dades` **sense** recrear-lo amb un
   bloc `moved`.
3. Prova d'aplicar amb una frase de pas incorrecta. Quin error dona?

## Autoavaluació

??? question "Per què `aes_gcm` i no un xifratge sense autenticació?"
    Perquè GCM detecta qualsevol modificació del text xifrat. Un atacant no pot alterar l'estat perquè
    OpenTofu actuï diferent sense que el desxifratge falli.

??? question "Xifrar l'estat substitueix tenir el bucket S3 privat?"
    No, són capes diferents (defensa en profunditat). El bucket privat i amb TLS evita l'accés; el xifratge
    d'OpenTofu protegeix el contingut fins i tot si algú hi arriba.

??? question "Què fa el bloqueig de l'estat?"
    Evita que dues execucions modifiquin l'estat alhora. La segona espera o falla amb un missatge de bloqueig.

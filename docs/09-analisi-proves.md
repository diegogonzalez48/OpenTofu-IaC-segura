# 2.3 · Anàlisi estàtica i proves

!!! abstract "Objectius"
    - Trobar errors i males configuracions de seguretat **abans** de crear res.
    - Fer servir `tofu fmt`, `tofu validate`, TFLint, Trivy i Checkov.
    - Escriure proves automàtiques amb `tofu test` i comprovacions amb `check`, `precondition` i
      `postcondition`.

## La piràmide de controls

```text
                 ▲  més lent / més car
   proves amb recursos reals (tofu test, command = apply)
   anàlisi de seguretat (Trivy, Checkov)
   linting (TFLint)
   validació (tofu validate)
   format (tofu fmt)
                 ▼  més ràpid / es fa a cada canvi
```

## 1. Format i validació (integrats)

```bash
tofu fmt -recursive -check -diff   # falla si el format no és l'estàndard
tofu init -backend=false
tofu validate                      # sintaxi, tipus, referències
```

## 2. TFLint

Detecta errors que `validate` no veu: tipus d'instància inexistents, arguments obsolets, convencions…

```bash
tflint --init
tflint --recursive
```

## 3. Anàlisi de seguretat: Trivy i Checkov

Comproven el codi contra centenars de regles (CIS, bones pràctiques dels proveïdors):

```bash
trivy config exemples/10-aws-academy/01-infra
checkov -d exemples/10-aws-academy/01-infra --framework terraform
```

Exemples de troballes típiques i com les resol el codi del curs:

| Troballa | Solució als exemples |
| --- | --- |
| Instància sense IMDSv2 obligatori | `metadata_options { http_tokens = "required" }` |
| Disc EBS sense xifrar | `root_block_device { encrypted = true }` |
| Grup de seguretat obert a `0.0.0.0/0` | Cap entrada per defecte; SSH/RDP només des d'`ip_admin` /32 |
| Bucket S3 sense xifratge / públic / sense versions | `00-estat-remot` ho configura tot |
| Grup de seguretat per defecte amb regles | `aws_default_security_group` sense regles |

!!! tip "Silenciar una regla, amb justificació"
    Algunes troballes no apliquen al laboratori (p. ex. «el bucket no té replicació entre regions»). Es poden
    silenciar amb un comentari, però **sempre explicant per què**:
    `# trivy:ignore:AVD-AWS-0089 Laboratori: sense registre d'accés al bucket de l'estat`

## 4. Comprovacions dins del codi

| Bloc | Quan s'avalua | Si falla |
| --- | --- | --- |
| `validation` (variable) | En llegir la variable | Error, s'atura |
| `precondition` (recurs, sortida) | Abans de crear/llegir | Error, s'atura |
| `postcondition` (recurs) | Després de crear/llegir | Error |
| `check` (bloc independent) | Al final de cada `plan`/`apply` | **Avís**, no s'atura |

Exemple real de `precondition` (`10-aws-academy/01-infra/seguretat.tf`): si demanes obrir SSH però no has dit
des de quina IP, s'atura:

```hcl
lifecycle {
  precondition {
    condition     = var.ip_admin != null
    error_message = "Amb acces_ssh = true cal indicar ip_admin (la teva IP amb /32)."
  }
}
```

I un `check` per vigilar en continu (només avisa):

```hcl
check "imdsv2" {
  assert {
    condition     = alltrue([for i in aws_instance.linux : i.metadata_options[0].http_tokens == "required"])
    error_message = "Hi ha alguna instància sense IMDSv2 obligatori."
  }
}
```

## 5. Proves amb `tofu test`

`tofu test` executa fitxers `*.tftest.hcl`. Cada bloc `run` fa un `plan` o un `apply` amb unes variables i
comprova resultats amb `assert`. També es pot comprovar que una entrada incorrecta **falla**
(`expect_failures`): és la manera de provar els controls de seguretat.

Les proves del mòdul `cloud-init-segur`:

```hcl title="exemples/moduls/cloud-init-segur/tests/cloud_init.tftest.hcl"
--8<-- "moduls/cloud-init-segur/tests/cloud_init.tftest.hcl"
```

```bash
cd exemples/moduls/cloud-init-segur
tofu init
tofu test
```

```text
tests/cloud_init.tftest.hcl... pass
  run "ubuntu_bastionat"... pass
  run "almalinux_sense_ssh"... pass
  run "rebutja_claus_rsa"... pass
  run "rebutja_root"... pass
  run "rebutja_nom_host_invalid"... pass
  run "port_22_sense_claus"... pass

Success! 6 passed, 0 failed.
```

Amb `command = apply`, `tofu test` crea recursos reals, comprova i **els destrueix en acabar**. Per a proves
sense credencials es poden simular proveïdors amb `mock_provider`.

## Exercicis

1. Instal·la Trivy i analitza `10-aws-academy/01-infra`. Canvia `encrypted = true` per `false` i torna-hi.
   Quina regla salta i amb quina severitat?
2. Afegeix una prova al mòdul que comprovi que, amb `familia = "ubuntu"`, el `user_data` conté
   `ufw allow 22/tcp`.
3. Afegeix el bloc `check "imdsv2"` a `01-infra` i fes `tofu plan`.

## Autoavaluació

??? question "Quina diferència hi ha entre `precondition` i `check`?"
    `precondition` atura l'execució si no es compleix. `check` només mostra un avís i deixa continuar: serveix
    per vigilar condicions que no han de bloquejar (p. ex. derives).

??? question "Per què és valuós provar que una entrada incorrecta falla?"
    Perquè les validacions són controls de seguretat. Si algú les esborra o les afebleix, la prova ho detecta.

??? question "Trivy i Checkov substitueixen la revisió humana?"
    No. Troben males configuracions conegudes, però no entenen el context (p. ex. si aquell port obert és
    realment necessari). Són un complement a la revisió del *pull request*.

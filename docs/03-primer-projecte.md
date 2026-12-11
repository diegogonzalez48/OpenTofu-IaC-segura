# 1.3 · El primer projecte

!!! abstract "Objectius"
    - Executar el cicle complet `init → plan → apply → destroy` sense núvol ni credencials.
    - Llegir un pla i entendre els símbols `+`, `~`, `-` i `-/+`.
    - Conèixer el bloc `terraform`, els proveïdors, els recursos i les sortides.

## El codi

Carpeta `exemples/01-hola-tofu`. Crea un nom aleatori de servidor i un fitxer de text:

```hcl title="exemples/01-hola-tofu/main.tf"
--8<-- "01-hola-tofu/main.tf"
```

### Anatomia d'un bloc

```text
resource  "local_file"   "benvinguda"  {
   │         │               │
   │         │               └── nom local (el tries tu; únic dins la configuració)
   │         └── tipus de recurs: <proveïdor>_<cosa>
   └── tipus de bloc
  filename = "…"   ◄── arguments: clau = valor
}
```

Per referir-te a un recurs des d'un altre fas servir `<tipus>.<nom>.<atribut>`, per exemple
`random_pet.servidor.id`. Aquesta referència també diu a OpenTofu **l'ordre**: primer el nom, després el
fitxer.

## Pas a pas

```bash
cd exemples/01-hola-tofu
tofu init
```

`init` baixa els proveïdors `random` i `local` del registre d'OpenTofu, els desa a `.terraform/` i crea
`.terraform.lock.hcl` amb la versió i la suma exactes de cada un.

```bash
tofu plan
```

```text
  # local_file.benvinguda will be created
  + resource "local_file" "benvinguda" {
      + content         = (known after apply)
      + file_permission = "0640"
      + filename        = "./sortida/benvinguda.txt"
      ...
  # random_pet.servidor will be created
  + resource "random_pet" "servidor" { ... }

Plan: 2 to add, 0 to change, 0 to destroy.
```

| Símbol | Significat | Cal vigilar? |
| --- | --- | --- |
| `+` | crear | Poc |
| `~` | modificar sense recrear | Una mica |
| `-` | destruir | **Molt** |
| `-/+` o `+/-` | substituir (destruir i crear de nou) | **Molt**: es perden les dades de dins |
| `<=` | llegir una font de dades | No |

```bash
tofu apply      # revisa el pla i escriu yes
cat sortida/benvinguda.txt
tofu output nom_servidor
```

Torna a executar `tofu apply`: *No changes*. Ara canvia `length = 2` per `length = 3` i fes `tofu plan`.
Veuràs que el nom i el fitxer es **substitueixen** (`-/+`), perquè `random_pet` no es pot modificar.

Per acabar:

```bash
tofu destroy
```

## Fitxers que han aparegut

| Fitxer | Què és | Es puja a Git? |
| --- | --- | --- |
| `.terraform/` | Proveïdors baixats (binaris) | **No** |
| `.terraform.lock.hcl` | Versions i sumes fixades | **Sí** |
| `terraform.tfstate` | Estat: què s'ha creat | **Mai** |
| `terraform.tfstate.backup` | Còpia de l'estat anterior | **Mai** |

## Organització dels fitxers

OpenTofu llegeix **tots** els `.tf` d'una carpeta com si fossin un sol fitxer. Per convenció:

| Fitxer | Contingut |
| --- | --- |
| `versions.tf` | Bloc `terraform` amb la versió d'OpenTofu i els proveïdors |
| `providers.tf` | Configuració dels proveïdors |
| `variables.tf` | Variables d'entrada |
| `main.tf` (o per temes: `xarxa.tf`, `ec2.tf`…) | Recursos |
| `outputs.tf` | Sortides |

!!! info "🔒 Seguretat · Fixa versions des del primer projecte"
    `version = "~> 3.7"` vol dir «3.7 o superior, però dins la 3.x». Sense restricció, un `tofu init` futur
    podria baixar una versió major nova amb canvis incompatibles o, en el pitjor cas, una versió compromesa.
    I `required_version = ">= 1.11.0"` evita que algú apliqui el codi amb un OpenTofu antic que no entén
    funcions de seguretat com els valors efímers.

## Exercicis

1. Afegeix un segon recurs `random_integer` (entre 100 i 199) i fes que el fitxer digui també el VMID.
2. Canvia el permís del fitxer a `0600`. Quin símbol surt al pla?
3. Esborra el fitxer `sortida/benvinguda.txt` a mà i executa `tofu plan`. Què detecta OpenTofu? Com
   s'anomena aquesta situació?

## Autoavaluació

??? question "Què indica `-/+` en un pla i per què és perillós?"
    Que el recurs es destruirà i se'n crearà un de nou. En un servidor real vol dir perdre el disc, la IP i
    tot el que hi hagi a dins si no està desat en un altre lloc.

??? question "Què passa si esborres a mà un recurs que OpenTofu gestiona?"
    Al següent `plan` ho detecta (refresca l'estat amb la realitat) i proposa tornar-lo a crear. És una
    **deriva** (*drift*): la realitat s'ha separat del codi.

??? question "Per què `content` surt com `(known after apply)`?"
    Perquè depèn de `random_pet.servidor.id`, que encara no existeix: el nom es genera durant l'`apply`.

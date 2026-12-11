# 1.4 · Variables, locals i sortides

!!! abstract "Objectius"
    - Parametritzar una configuració amb variables tipades i validades.
    - Fer càlculs reutilitzables amb `locals` i expressions `for`.
    - Exposar resultats amb `output` sense filtrar secrets.

## Analogia: un formulari ben dissenyat

Una variable és un **camp d'un formulari**: té un nom, un tipus (text, número, llista…), un valor per defecte i
unes regles («l'IP ha de ser vàlida»). Si l'usuari omple malament el formulari, és millor rebutjar-lo a
l'entrada que descobrir l'error quan el servidor ja està mig creat.

## Les variables de l'exemple

Carpeta `exemples/02-variables`: genera un inventari d'Ansible a partir d'un mapa de servidors.

```hcl title="exemples/02-variables/variables.tf"
--8<-- "02-variables/variables.tf"
```

### Tipus disponibles

| Tipus | Exemple |
| --- | --- |
| `string`, `number`, `bool` | `"lab"`, `2048`, `true` |
| `list(string)` | `["10.10.10.10", "10.10.10.11"]` |
| `map(string)` | `{ ubu01 = "ubuntu", alma01 = "almalinux" }` |
| `object({...})` | un registre amb camps de tipus diferents |
| `optional(tipus, defecte)` | camp opcional dins d'un objecte |

### D'on surten els valors (de menys a més prioritat)

1. `default` de la variable
2. Fitxer `terraform.tfvars` o `*.auto.tfvars`
3. `-var-file=fitxer.tfvars`
4. Variables d'entorn `TF_VAR_nom` (p. ex. `TF_VAR_entorn=proves`)
5. `-var 'nom=valor'` a la línia d'ordres

```hcl title="exemples/02-variables/terraform.tfvars.example"
--8<-- "02-variables/terraform.tfvars.example"
```

## Locals i expressions `for`

```hcl title="exemples/02-variables/main.tf"
--8<-- "02-variables/main.tf"
```

La línia clau és un **`for` amb filtre**: «per a cada servidor, si el seu SO és X, dona'm el nom».

```hcl
[for nom, s in var.servidors : nom if s.so == so]
```

Prova expressions a la consola interactiva (no toca res):

```bash
cd exemples/02-variables
cp terraform.tfvars.example terraform.tfvars
tofu init
tofu console
> local.per_so
> [for n, s in var.servidors : upper(n)]
> cidrhost("10.10.10.0/24", 21)
```

## Sortides

```hcl title="exemples/02-variables/outputs.tf"
--8<-- "02-variables/outputs.tf"
```

Les sortides es llegeixen amb `tofu output` (o `tofu output -json` per a altres programes) i són la manera
com un mòdul retorna valors a qui el crida.

!!! info "🔒 Seguretat · Validar l'entrada i amagar els secrets"
    - **Validació**: els blocs `validation` són el teu primer control d'entrada. Rebutgen sistemes sense
      suport, IP mal escrites o, com veurem a AWS, un `0.0.0.0/0` on hauria d'anar una sola IP.
    - **`sensitive = true`**: OpenTofu no mostra el valor a `plan`, `apply` ni `output` (surt
      `(sensitive value)`). Però **atenció**: el valor sí que es desa a l'estat. Ho resoldrem a
      [1.5](05-estat.md) i [2.1](07-secrets.md).
    - **Els secrets no van a `terraform.tfvars`**: aquest fitxer acaba copiat, enviat per correu o pujat per
      error. Fes servir `TF_VAR_…` o un gestor de secrets.
    - Una sortida que deriva d'un valor sensible també ha de ser `sensitive`; si no, OpenTofu dona error.
      No ho «arreglis» amb `nonsensitive()` sense pensar-hi.

## Exercicis

1. Afegeix una validació perquè la memòria de cada servidor estigui entre 512 i 16384 MiB.
2. Afegeix el servidor `kali01` amb `so = "kali-rolling"`. Què passa? Per què és bo que passi?
3. Crea una sortida `ips` que sigui un mapa `nom => ip` fent servir una expressió `for`.
4. Executa `TF_VAR_contrasenya_inicial=Secret123 tofu apply` i mira la sortida `te_contrasenya`. Surt la
   contrasenya enlloc de la pantalla?

## Autoavaluació

??? question "Quina diferència hi ha entre una variable i un local?"
    La variable és una **entrada** que ve de fora (qui fa servir el codi la pot canviar). El local és un
    **càlcul intern** a partir de variables, recursos o altres locals; no es pot canviar des de fora.

??? question "Si una variable té `sensitive = true`, el seu valor és segur a l'estat?"
    No. `sensitive` només amaga el valor a la pantalla i als registres. A l'estat es desa en clar. Cal xifrar
    l'estat o fer servir valors efímers.

??? question "Què guanyes amb `optional(number, 2048)` dins d'un `object`?"
    Que qui omple el mapa no està obligat a posar la memòria a tots els servidors: si no la posa, s'assumeix
    2048. El codi és més curt i més difícil d'omplir malament.

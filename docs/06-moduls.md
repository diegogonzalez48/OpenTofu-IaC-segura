# 1.6 · Mòduls, count i for_each

!!! abstract "Objectius"
    - Crear i fer servir un mòdul propi.
    - Multiplicar recursos amb `for_each` i `count`, i saber quan triar cadascun.
    - Entendre el mòdul `cloud-init-segur`, que reutilitzarem a AWS, Proxmox i VirtualBox.

## Analogia: mòduls com a peces de LEGO

Un mòdul és una **peça reutilitzable** amb entrades (variables) i sortides (outputs). Qualsevol carpeta amb
fitxers `.tf` és un mòdul; la carpeta on executes `tofu` és el *mòdul arrel*. Si escrius bé una peça de
«servidor bastionat», la pots fer servir cent vegades i, si hi trobes un error, el corregeixes en un sol lloc.

## El mòdul `cloud-init-segur`

[cloud-init](https://cloud-init.io/) és l'estàndard per configurar una màquina a la primera arrencada (usuaris,
claus, paquets…). Tant AWS com Proxmox i VirtualBox l'accepten. El nostre mòdul genera un fitxer cloud-init
amb una **línia base de bastionament**:

- usuari `admin` sense contrasenya i només amb **claus SSH modernes**;
- **SSH** sense accés de root ni contrasenyes, màxim 3 intents;
- **actualitzacions de seguretat automàtiques** (`unattended-upgrades` o `dnf-automatic`);
- **tallafocs local** (`ufw` o `firewalld`) que només obre els ports indicats.

=== "Variables"

    ```hcl title="exemples/moduls/cloud-init-segur/variables.tf"
    --8<-- "moduls/cloud-init-segur/variables.tf"
    ```

=== "Lògica"

    ```hcl title="exemples/moduls/cloud-init-segur/main.tf"
    --8<-- "moduls/cloud-init-segur/main.tf"
    ```

=== "Sortides"

    ```hcl title="exemples/moduls/cloud-init-segur/outputs.tf"
    --8<-- "moduls/cloud-init-segur/outputs.tf"
    ```

!!! info "🔒 Seguretat · Per què `yamlencode()` i no una plantilla de text"
    Si enganxéssim les variables dins d'un text YAML, un valor maliciós amb salts de línia podria afegir
    directives noves (una mena d'*injecció*). Construint un objecte i convertint-lo amb `yamlencode()`, cada
    valor queda com a dada i mai com a estructura. A més, les validacions rebutgen claus RSA, l'usuari
    `root` i noms de host no vàlids **abans** de crear res.

## Fer servir el mòdul: `for_each` i `count`

```hcl title="exemples/04-moduls/main.tf"
--8<-- "04-moduls/main.tf"
```

```bash
cd exemples/04-moduls
export TF_VAR_claus_ssh='["'"$(cat ~/.ssh/id_ed25519.pub)"'"]'
tofu init
tofu apply
ls sortida/
cat sortida/alma01.yaml
```

### `for_each` o `count`?

| | `for_each` | `count` |
| --- | --- | --- |
| Identificador | La clau del mapa (`module.cloud_init["alma01"]`) | Un número (`module.web[0]`) |
| Si treus un element del mig | Només desapareix aquell | **Es renumeren els següents** i es poden recrear |
| Ús típic | Elements amb identitat pròpia (servidors amb nom) | N còpies idèntiques, o `count = var.crea ? 1 : 0` |

!!! warning "La trampa de `count`"
    Amb `count = 3` (web-1, web-2, web-3), si esborres web-1, l'antic web-2 passa a ser l'índex 0 i el pla
    proposa **substituir** màquines que no volies tocar. Per a servidors amb nom, fes servir `for_each`.

## Mòduls externs

Un mòdul pot venir del registre d'OpenTofu, d'un repositori Git o d'una carpeta local:

```hcl
module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "~> 6.0"            # fixa SEMPRE la versió
}

module "intern" {
  # Fixat per commit: immutable, encara que algú mogui l'etiqueta
  source = "git::https://github.com/organitzacio/moduls.git//cloud-init?ref=3f1c2a9d…"
}
```

Abans de fer servir un mòdul extern, **llegeix-ne el codi**: s'executarà amb les teves credencials. En parlem
a [2.2](08-cadena.md).

## Exercicis

1. Afegeix `bastio01` (AlmaLinux) al mapa `servidors` i aplica. Quants recursos nous surten al pla?
2. Posa `copies_web = 3`, aplica, i després `copies_web = 2`. Quin `web-*` s'esborra?
3. Afegeix al mòdul una variable `motd` (missatge de benvinguda) que es desi a `/etc/motd` amb
   `write_files`. Recorda afegir-la a les proves (pàgina 2.3).

## Autoavaluació

??? question "Quina diferència hi ha entre `module.web[0]` i `module.cloud_init[\"alma01\"]`?"
    El primer és una instància creada amb `count` (identificada per posició); el segon, amb `for_each`
    (identificada per clau). La clau és estable encara que canviï l'ordre o s'esborrin altres elements.

??? question "Per què el mòdul `cloud-init-segur` no declara cap proveïdor?"
    Perquè només fa servir funcions del llenguatge (no crea recursos). Així es pot reutilitzar amb qualsevol
    plataforma i es pot provar sense credencials ni xarxa.

??? question "Per què és millor fixar un mòdul Git per commit que per etiqueta?"
    Una etiqueta es pot moure a un altre commit (per error o malícia). Un hash de commit és immutable.

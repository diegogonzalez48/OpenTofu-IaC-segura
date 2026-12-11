# 1.1 · Què és la IaC i OpenTofu

!!! abstract "Objectius"
    - Entendre què vol dir *infraestructura com a codi* (IaC) i per què millora la seguretat.
    - Distingir l'enfocament declaratiu de l'imperatiu.
    - Conèixer les peces d'OpenTofu: configuració, proveïdors, estat i el cicle `init → plan → apply`.

## El problema: els clics no deixen rastre

Has muntat un servidor web fent clics a la consola. Funciona. Sis mesos després:

- Algú ha obert el port 22 «un moment» i no l'ha tancat.
- Cal muntar-ne un segon d'igual i ningú recorda quines opcions es van triar.
- Un auditor pregunta qui va canviar el grup de seguretat i quan.

Tot això té la mateixa causa: **la configuració només existeix dins la consola**. La IaC la treu d'allà i la
posa en fitxers de text que es versionen amb Git, es revisen i es poden tornar a aplicar.

| Sense IaC (clics) | Amb IaC (codi) |
| --- | --- |
| Cada servidor és lleugerament diferent | El mateix codi dona el mateix resultat |
| Els canvis no queden registrats | Cada canvi és un *commit* amb autor, data i motiu |
| Revisar = entrar a la consola i mirar | Revisar = llegir un *pull request* |
| Desfer un error és difícil | `git revert` + `tofu apply` |
| La seguretat depèn de la memòria | La seguretat és al codi i es comprova automàticament |

## Declaratiu contra imperatiu

=== "Imperatiu (guió Bash)"

    ```bash
    # Has de pensar en TOTS els casos: ja existeix? cal canviar-lo? i si falla a la meitat?
    if ! aws ec2 describe-instances --filters Name=tag:Name,Values=web | grep -q InstanceId; then
      aws ec2 run-instances --image-id ami-… --instance-type t3.micro …
    fi
    ```

=== "Declaratiu (OpenTofu)"

    ```hcl
    # Només descrius el resultat. OpenTofu decideix si cal crear, canviar o no fer res.
    resource "aws_instance" "web" {
      ami           = "ami-…"
      instance_type = "t3.micro"
    }
    ```

Aplicar dues vegades el codi declaratiu no crea dos servidors: la segona vegada OpenTofu veu que ja hi és i
no fa res. Aquesta propietat s'anomena **idempotència**.

## OpenTofu en una imatge

```text
          ┌──────────────── el teu equip ────────────────┐
          │                                               │
 *.tf ───►│  tofu  ──►  proveïdor aws      ──► API d'AWS  │──►  EC2, VPC, S3…
 (codi)   │        ──►  proveïdor proxmox  ──► API de PVE │──►  màquines, discs…
          │        ──►  proveïdor local    ──► disc local │──►  fitxers
          │     ▲                                         │
          │     └──── terraform.tfstate (què ha creat) ───┘
          └───────────────────────────────────────────────┘
```

| Peça | Què és | Analogia |
| --- | --- | --- |
| **Configuració** (`*.tf`) | Fitxers en llenguatge HCL que descriuen la infraestructura | El plànol de la casa |
| **Proveïdor** (*provider*) | Connector que sap parlar amb una API (AWS, Proxmox…) | L'industrial especialista |
| **Recurs** (`resource`) | Un objecte que OpenTofu crea i gestiona | Una paret, una finestra |
| **Font de dades** (`data`) | Informació que només es llegeix (p. ex. la darrera AMI d'Ubuntu) | Consultar el cadastre |
| **Estat** (*state*) | Registre del que OpenTofu ha creat i amb quins identificadors | L'inventari de l'obra |
| **Mòdul** | Un conjunt de fitxers reutilitzable | Una habitació prefabricada |

## El cicle de treball

```text
  escriure *.tf ─► tofu init ─► tofu plan ─► (revisar!) ─► tofu apply ─► … ─► tofu destroy
                   prepara      què farà?                   ho fa              ho desfà
```

| Ordre | Què fa | Toca la infraestructura? |
| --- | --- | --- |
| `tofu init` | Baixa proveïdors i mòduls, configura on es desa l'estat | No |
| `tofu fmt` | Posa el codi en format estàndard | No |
| `tofu validate` | Comprova la sintaxi i els tipus | No |
| `tofu plan` | Compara codi i estat, i mostra el pla d'accions | No (només llegeix) |
| `tofu apply` | Executa el pla (demana `yes`) | **Sí** |
| `tofu destroy` | Esborra tot el que gestiona aquella configuració | **Sí** |

## OpenTofu i Terraform

L'agost de 2023 HashiCorp va canviar la llicència de Terraform a una que ja no és de codi obert (BSL). La
comunitat va crear **OpenTofu** a partir de la darrera versió oberta, sota la **Linux Foundation** i amb
llicència MPL 2.0. Fan servir el mateix llenguatge i els mateixos proveïdors; el que aprens aquí serveix per
a tots dos. Les diferències (OpenTofu té, per exemple, **xifratge de l'estat** integrat) són a
l'[Annex B](annex-b-terraform.md).

!!! info "🔒 Seguretat · Per què la IaC és una eina de seguretat"
    - **Traçabilitat**: Git respon «qui, quan i per què» de cada canvi (requisit d'ISO 27001 i de l'ENS).
    - **Revisió per parelles**: cap canvi arriba a producció sense que un altre l'hagi llegit.
    - **Anàlisi automàtica**: eines com Trivy o Checkov troben ports oberts o discs sense xifrar *abans*
      que existeixin ([2.3](09-analisi-proves.md)).
    - **Detecció de derives**: `tofu plan` revela canvis fets a mà fora del codi.
    - **Recuperació**: després d'un incident, es pot reconstruir l'entorn net des del codi.

    Però també **concentra el risc**: qui controla el repositori i les credencials controla la
    infraestructura. Per això el bloc 2 està dedicat a protegir-los.

## Exercicis

1. Pensa en una tasca que hagis fet a mà a 0374 o 0378 (crear una VM, obrir un port). Escriu en tres línies
   com la descriuries de manera declarativa.
2. Busca a la documentació oficial (<https://opentofu.org/docs/>) la diferència entre `resource` i `data`.

## Autoavaluació

??? question "Què passa si executes `tofu apply` dues vegades seguides sense canviar el codi?"
    La segona vegada OpenTofu compara el codi amb l'estat, veu que tot coincideix i respon
    *No changes*. És la idempotència.

??? question "`tofu plan` pot modificar la infraestructura?"
    No. Només llegeix l'estat i consulta les APIs per detectar diferències. Qui modifica és `apply` (i
    `destroy`).

??? question "Per què l'estat és una peça delicada des del punt de vista de la seguretat?"
    Perquè conté identificadors, adreces i sovint **valors secrets** (contrasenyes generades, claus) en clar.
    Ho veurem a la pàgina [1.5](05-estat.md).

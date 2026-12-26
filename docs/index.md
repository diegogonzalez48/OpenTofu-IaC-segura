# OpenTofu segur

**Infraestructura com a codi, pas a pas i amb la seguretat posada des del primer dia.**

Aquest web t'ensenya a crear servidors, xarxes i tallafocs escrivint fitxers de text en lloc de fer clics. Ho
fem amb [OpenTofu](https://opentofu.org/), l'alternativa oberta a Terraform, i ho apliquem a tres llocs que
tens a l'abast: **AWS Academy**, **Proxmox VE** i **VirtualBox**. Els sistemes que despleguem són versions amb
suport llarg: **Ubuntu Server 26.04 LTS**, **AlmaLinux 10** i **Windows Server 2025**.

!!! tip "Com fer servir aquest web"
    1. Segueix les pàgines en ordre: cada una dura entre 30 i 90 minuts.
    2. Tot el codi que veus és a la carpeta [`exemples/`](https://github.com/diegogonzalez48/OpenTofu-IaC-segura/tree/main/exemples)
       del repositori i es comprova automàticament a cada canvi. Clona'l i treballa-hi.
    3. Cada pàgina acaba amb **exercicis** i una **autoavaluació** (clica la pregunta per veure la resposta).
    4. Les caixes 🔒 **Seguretat** expliquen el perquè de cada decisió. No te les saltis.

## La idea en 30 segons

Imagina una **recepta de cuina**. En lloc d'explicar a algú «talla la ceba, ara posa oli…» (manera
*imperativa*), li dones la foto del plat acabat i ell s'espavila (manera *declarativa*). Amb OpenTofu escrius
la «foto» de la infraestructura que vols:

```hcl
resource "aws_instance" "web" {
  ami           = "ami-…"   # Ubuntu 26.04
  instance_type = "t3.micro"
}
```

i OpenTofu calcula què ha de crear, canviar o esborrar perquè la realitat s'hi assembli:

```text
 el que vols (codi)  ──┐
                       ├──►  tofu plan  ──►  «crearé 1, canviaré 0, esborraré 0»  ──►  tofu apply
 el que hi ha (estat) ─┘
```

## Itinerari

| Bloc | Pàgines | Què aprens |
| --- | --- | --- |
| **0** | [Laboratori i versions](laboratori.md) | Què necessites i quines versions fem servir |
| **1 · Fonaments** | [1.1](01-iac.md) · [1.2](02-installacio.md) · [1.3](03-primer-projecte.md) · [1.4](04-variables.md) · [1.5](05-estat.md) · [1.6](06-moduls.md) | Llenguatge HCL, cicle de treball, variables, estat i mòduls |
| **2 · Seguretat** | [2.1](07-secrets.md) · [2.2](08-cadena.md) · [2.3](09-analisi-proves.md) · [2.4](10-cicd.md) | Secrets, cadena de subministrament, anàlisi estàtica, proves i CI/CD |
| **3 · Integracions** | [3.1 AWS Academy](11-aws-academy.md) · [3.2 Proxmox VE](12-proxmox.md) · [3.3 VirtualBox](13-virtualbox.md) | Desplegar servidors bastionats a cada plataforma |
| **Annexos** | [A](annex-a-proveidors.md) · [B](annex-b-terraform.md) · [C](annex-c-xuleta.md) · [D](annex-d-errors.md) · [E](annex-e-glossari.md) | Altres proveïdors, Terraform, xuleta, errors i glossari |

## Els principis de seguretat que repetirem

| Principi | Com es veu a OpenTofu |
| --- | --- |
| **Res de secrets al codi** | Credencials per variables d'entorn; `sensitive`, `ephemeral` i atributs *write-only* |
| **L'estat és confidencial** | Xifratge de l'estat i dels plans; estat remot amb versions i sense accés públic |
| **Mínim privilegi** | Token de Proxmox amb un rol propi; cap port obert per defecte; usuaris sense root |
| **Defensa en profunditat** | Tallafocs del núvol o de l'hipervisor **i** tallafocs dins el sistema |
| **Cadena de subministrament controlada** | Versions fixades, fitxer de bloqueig, imatges verificades amb sha256 |
| **Revisar abans d'aplicar** | `tofu plan` sempre; anàlisi estàtica i proves a cada canvi |
| **Tot reproduïble** | El mateix codi crea el mateix entorn; el que no és al codi, no existeix |

## Per a qui és

Per a alumnat d'ASIX (perfil ciberseguretat) i per a qualsevol persona que sàpiga fer servir una terminal i
conegui una mica de xarxes. No cal saber programar: HCL s'assembla més a omplir un formulari que a programar.

!!! note "Llicència i autoria"
    Material docent de Diego González (curs 2026-27), amb llicència [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/deed.ca). Les marques citades són dels seus propietaris.
    OpenTofu és un projecte de la Linux Foundation; Terraform és una marca d'HashiCorp.

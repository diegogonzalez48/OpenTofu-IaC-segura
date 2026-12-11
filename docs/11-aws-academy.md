# 3.1 · AWS Academy (Learner Lab)

!!! abstract "Objectius"
    - Connectar OpenTofu amb un **AWS Academy Learner Lab** respectant-ne les limitacions.
    - Crear un estat remot segur a S3 (xifrat, amb versions, privat, només TLS i amb bloqueig).
    - Desplegar una VPC i servidors **Ubuntu 26.04**, **AlmaLinux 10** i, opcionalment, **Windows Server
      2025**, sense cap port obert: administració amb **Session Manager**.

## Què és el Learner Lab i què el fa diferent

El Learner Lab és un compte d'AWS real però **limitat** que el professorat obre per al curs. El que cal
saber abans de començar:

| Característica | Conseqüència per a OpenTofu |
| --- | --- |
| Només les regions `us-east-1` i `us-west-2` | Les variables `regio` ho validen |
| **No es poden crear rols IAM** | Fem servir el rol `LabRole` i el perfil `LabInstanceProfile` que ja existeixen |
| Credencials **temporals** (sessions de 4 h) amb `aws_session_token` | Cal tornar-les a copiar a cada sessió |
| Crèdit limitat per alumne | `tofu destroy` en acabar; Windows desactivat per defecte |
| En acabar la sessió les instàncies s'aturen | En tornar a començar, s'engeguen soles |
| Alguns serveis i tipus d'instància estan restringits | Fem servir `t3.micro` (Linux) i `t3.medium` (Windows) |

!!! note "Les restriccions poden canviar"
    Consulta sempre el fitxer **Readme** del teu Learner Lab: és el document que mana.

## Pas 1 · Credencials

1. Entra a AWS Academy → el teu curs → *Modules* → **Launch AWS Academy Learner Lab** → **Start Lab**.
2. Quan el punt sigui verd, obre **AWS Details → AWS CLI → Show** i copia el bloc a `~/.aws/credentials`:

```ini title="~/.aws/credentials (Linux) · %USERPROFILE%\.aws\credentials (Windows)"
[default]
aws_access_key_id=ASIA…
aws_secret_access_key=…
aws_session_token=IQoJb3JpZ2lu…
```

```bash
chmod 600 ~/.aws/credentials        # només tu el pots llegir
aws sts get-caller-identity         # ha de mostrar …assumed-role/voclabs/…
```

!!! info "🔒 Seguretat"
    Aquestes credencials no van mai al codi, al `terraform.tfvars` ni al repositori. Que siguin temporals
    limita el dany si es filtren, però no l'elimina: durant 4 hores permeten fer el mateix que tu.

## Pas 2 · Estat remot segur (una sola vegada)

`exemples/10-aws-academy/00-estat-remot` crea el bucket on es desarà l'estat de la infraestructura.

```hcl title="exemples/10-aws-academy/00-estat-remot/main.tf"
--8<-- "10-aws-academy/00-estat-remot/main.tf"
```

```bash
cd exemples/10-aws-academy/00-estat-remot
tofu init
tofu apply -var 'prefix=asix2-dg'
tofu output bucket_estat
```

Cinc controls en un bucket: **versions** (recuperar estats anteriors), **xifratge en repòs**, **bloqueig de
l'accés públic**, **política que rebutja connexions sense TLS** i **noms únics** amb l'ID del compte.

## Pas 3 · La infraestructura

```text
                         Internet
                            │
                     ┌──────┴──────┐  Internet Gateway
 VPC 10.60.0.0/16    │             │
   ┌─────────────────┴─────────────┴──────────────────┐
   │ subxarxa pública 10.60.1.0/24                     │
   │   ubu01 (Ubuntu 26.04)   alma01 (AlmaLinux 10)   ws2025 (opcional)
   │   SG: cap entrada · sortida 80/443                │
   └───────────────────────────────────────────────────┘
          ▲ administració: AWS Systems Manager (Session Manager / Fleet Manager)
```

=== "versions.tf"

    ```hcl
    --8<-- "10-aws-academy/01-infra/versions.tf"
    ```

=== "providers.tf"

    ```hcl
    --8<-- "10-aws-academy/01-infra/providers.tf"
    ```

=== "variables.tf"

    ```hcl
    --8<-- "10-aws-academy/01-infra/variables.tf"
    ```

=== "dades.tf"

    ```hcl
    --8<-- "10-aws-academy/01-infra/dades.tf"
    ```

=== "xarxa.tf"

    ```hcl
    --8<-- "10-aws-academy/01-infra/xarxa.tf"
    ```

=== "seguretat.tf"

    ```hcl
    --8<-- "10-aws-academy/01-infra/seguretat.tf"
    ```

=== "ec2.tf"

    ```hcl
    --8<-- "10-aws-academy/01-infra/ec2.tf"
    ```

=== "outputs.tf"

    ```hcl
    --8<-- "10-aws-academy/01-infra/outputs.tf"
    ```

=== "Windows (PowerShell)"

    ```powershell
    --8<-- "10-aws-academy/01-infra/fitxers/windows-bastionat.ps1"
    ```

### Executar-ho

```bash
cd ../01-infra
cp backend.hcl.example backend.hcl            # posa-hi el nom del teu bucket
cp terraform.tfvars.example terraform.tfvars  # posa-hi el teu prefix
tofu init -backend-config=backend.hcl
tofu plan -out=infra.tfplan
tofu apply infra.tfplan
tofu output linux
```

Entra a un servidor **sense SSH ni ports oberts**:

```bash
aws ssm start-session --region us-east-1 --target i-0123456789abcdef0
# (cal el Session Manager plugin de l'AWS CLI)
```

o des de la consola: *EC2 → instància → Connect → Session Manager*. Per a Windows: *Systems Manager →
Fleet Manager → Remote Desktop*.

## Les decisions de seguretat, una per una

| Decisió | Per què |
| --- | --- |
| Cap port d'entrada; accés per **SSM** | No hi ha res a atacar des d'internet: ni força bruta SSH ni RDP |
| SSH/RDP opcionals, només des d'una IP `/32` validada | Si cal, l'exposició és mínima; `0.0.0.0/0` és rebutjat |
| Sortida només 80/443 | Limita l'exfiltració i les connexions a serveis estranys (C2) |
| Grup de seguretat per defecte **sense regles** | Recomanació CIS: res nou queda obert per accident |
| **IMDSv2** obligatori, salt 1 | Evita el robatori de credencials de la instància per SSRF |
| Discs **xifrats** | Protecció de les dades en repòs i de les instantànies |
| AMIs per **propietari oficial** | Cadena de subministrament ([2.2](08-cadena.md)) |
| `ignore_changes = [ami]` | Una AMI nova no destrueix un servidor sense voler-ho |
| cloud-init bastionat | Mateixa línia base que a Proxmox i VirtualBox |
| Sense `get_password_data` a Windows | Evita la contrasenya d'Administrador a l'estat |
| *Write-only* a Secrets Manager | La contrasenya no passa ni pel pla ni per l'estat |
| Etiquetes per defecte | Saber de qui és cada recurs i què l'ha creat (inventari, costos, forense) |

## En acabar cada sessió

```bash
tofu destroy                     # a 01-infra
# l'estat remot (00-estat-remot) es pot deixar: té un cost mínim
```

I clica **End Lab** al Learner Lab.

## Exercicis

1. Desplega amb els valors per defecte i entra a `ubu01` per Session Manager. Comprova `sudo ufw status` i
   `sudo sshd -T | grep -i passwordauthentication`.
2. Activa `acces_ssh = true` **sense** posar `ip_admin`. Quin control t'atura? Després posa la teva IP
   (`curl -s https://checkip.amazonaws.com`) amb `/32` i connecta't amb `ssh admin@<ip>`.
3. Prova de posar `ip_admin = "0.0.0.0/0"`. Què passa?
4. Activa `crea_secret = true`, aplica i busca la contrasenya a l'estat (`tofu state pull`). Hi és?
5. Passa Trivy pel directori i resol (o justifica) cada troballa.
6. Repte: afegeix registres de flux de la VPC (`aws_flow_log`) cap a un bucket S3 i comprova si el Learner
   Lab t'ho permet.

## Autoavaluació

??? question "Per què fem servir `LabInstanceProfile` en lloc de crear un rol propi?"
    Perquè el Learner Lab no deixa crear rols IAM. Aquest perfil ja existeix i inclou els permisos de Systems
    Manager que necessitem per entrar sense SSH.

??? question "Si les instàncies no tenen cap port obert, com s'actualitzen?"
    Les connexions **de sortida** (80/443) estan permeses i les respostes tornen perquè els grups de seguretat
    tenen estat. Session Manager també funciona així: l'agent de la instància obre la connexió cap a AWS.

??? question "Què guanyes amb IMDSv2?"
    El servei de metadades exigeix un token obtingut amb una petició PUT. Un atac SSRF típic (fer que una
    aplicació vulnerable faci un GET a 169.254.169.254) ja no pot robar les credencials temporals.

??? question "Per què l'estat va a S3 i no al teu portàtil?"
    Perquè sobrevisqui al teu equip, es pugui compartir amb l'equip, tingui versions per recuperar-lo i
    bloqueig per evitar execucions simultànies.

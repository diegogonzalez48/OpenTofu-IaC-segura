# OpenTofu segur · Infraestructura com a codi

**🌐 Web: <https://diegogonzalez48.github.io/OpenTofu-IaC-segura/>**

Curs pràctic per aprendre [OpenTofu](https://opentofu.org/) de manera intuïtiva i amb la seguretat posada des
del primer dia, aplicat a **AWS Academy (Learner Lab)**, **Proxmox VE 9** i **VirtualBox 7.2**, amb sistemes de
suport llarg: **Ubuntu Server 26.04 LTS**, **AlmaLinux 10** i **Windows Server 2025**. Pensat per al CFGS ASIX
(perfil ciberseguretat), curs 2026-27.

| Bloc | Pàgines | Exemples |
| --- | --- | --- |
| 1 · Fonaments | IaC, instal·lació verificada, primer projecte, variables, estat xifrat, mòduls | `exemples/01`–`04`, `moduls/` |
| 2 · Seguretat | Secrets (efímers i *write-only*), cadena de subministrament, anàlisi estàtica i proves, CI/CD | `exemples/05`, `moduls/…/tests` |
| 3 · Integracions | AWS Academy, Proxmox VE, VirtualBox | `exemples/10`–`12` |
| Annexos | Altres proveïdors (Docker, libvirt, Azure, GCP…), Terraform, xuleta, errors, glossari | `exemples/20` |

## Estructura

```text
docs/        pàgines del web (Markdown)
exemples/    codi real d'OpenTofu; el web l'inclou directament (pymdownx.snippets)
.github/     publicació del web, auditoria i comprovació dels exemples
```

El codi que es veu al web **és** el de `exemples/`: no hi ha còpies que es puguin desincronitzar.

## Comprovacions automàtiques

| Workflow | Què fa |
| --- | --- |
| *Publica el web* | `zensical build --strict` i publicació a GitHub Pages |
| *Comprova els exemples d'OpenTofu* | `tofu fmt -check`, `tofu test` del mòdul i `tofu validate` de cada exemple (OpenTofu 1.13.11) |
| *Auditoria de seguretat* | `pip-audit` (PyPI i OSV) i enllaços trencats (lychee) |

Per activar Pages la primera vegada: **Settings → Pages → Build and deployment → Source: GitHub Actions**.

## Treballar en local

```bash
python3 -m venv .venv && . .venv/bin/activate
pip install --require-hashes -r requirements.txt
zensical serve          # http://127.0.0.1:8000

cd exemples/moduls/cloud-init-segur && tofu init && tofu test
```

## Manteniment

Mateixa plantilla que els webs de MP07, MP08, MP14, C037, C038, 0374, 0371 i 0378.

| Component | Versió fixada | Fi de suport |
| --- | --- | --- |
| OpenTofu (exemples i CI) | 1.13.11 | pegats fins a l'agost de 2027 (es mantenen les 3 darreres menors) |
| Proveïdors | `hashicorp/aws ~> 6.75`, `bpg/proxmox ~> 0.125.2`, `random ~> 3.7`, `local ~> 2.5`, `kreuzwerker/docker ~> 4.7` | Dependabot mensual |
| Zensical (generador) | 0.1.8 (beta, MIT) | sense data; manté `mkdocs.yml` |
| Python (CI) | 3.14 | 31/10/2030 |
| Runner de GitHub Actions | `ubuntu-26.04` | 29/05/2031 |
| Actions (checkout, setup-python, setup-opentofu, pages) | fixades per SHA | Node 24: 30/04/2028 |

**Automàtic**: Dependabot (actions i pip setmanal; proveïdors d'OpenTofu mensual, amb 7 dies d'espera); auditoria
a cada *push*, PR i l'1 de cada mes. Cal tenir actives les alertes de Dependabot i el *secret scanning* amb
*push protection* a *Settings → Advanced Security*.

**Revisions manuals**: cada vegada que surti una versió menor d'OpenTofu (aprox. cada 4-6 mesos), actualitzar
`TOFU_VERSION` a `.github/workflows/tofu.yml`, la pàgina *Laboratori i versions* i aquesta taula. Abans de
l'agost de 2027, deixar la 1.13. Cada setembre, revisar el Readme del Learner Lab i els privilegis de Proxmox.

### Actualitzar les dependències del web a mà

```bash
pip install pip-tools
pip-compile --generate-hashes --strip-extras --allow-unsafe -o requirements.txt requirements.in
pip-compile --generate-hashes --strip-extras --allow-unsafe -o .github/audit/requirements.txt .github/audit/requirements.in
```

## Autoria

Diego González · Institut · CFGS ASIX perfil ciberseguretat · 2026-27.

Els dibuixos són a `docs/assets/images/` i es generen amb `python3 eines/dibuixos/genera.py` (només biblioteca estàndard). No es retoquen a mà.

Contingut: [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/deed.ca).

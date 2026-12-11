# 1.2 · Instal·lació verificada

!!! abstract "Objectius"
    - Instal·lar OpenTofu des dels canals oficials a Ubuntu 26.04, AlmaLinux 10 i Windows.
    - Verificar que el que instal·les és autèntic (signatures i sumes).
    - Preparar Git i una clau SSH moderna per als exercicis.

!!! info "🔒 Seguretat · Per què «verificada»"
    OpenTofu tindrà accés a les teves credencials d'AWS i de Proxmox. Un binari manipulat podria
    robar-les. Per això l'instal·lem només des de repositoris oficials **signats** i, si el baixem a mà,
    comprovem la suma sha256.

## Ubuntu Server / Desktop 26.04 LTS

Repositori oficial APT signat amb GPG (instruccions de <https://opentofu.org/docs/intro/install/deb/>):

```bash
sudo apt-get update
sudo apt-get install -y apt-transport-https ca-certificates curl gnupg

# Claus de signatura del repositori
sudo install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://get.opentofu.org/opentofu.gpg | sudo tee /etc/apt/keyrings/opentofu.gpg >/dev/null
curl -fsSL https://packages.opentofu.org/opentofu/tofu/gpgkey | \
  sudo gpg --no-tty --batch --dearmor -o /etc/apt/keyrings/opentofu-repo.gpg >/dev/null
sudo chmod a+r /etc/apt/keyrings/opentofu.gpg /etc/apt/keyrings/opentofu-repo.gpg

# Font del repositori, lligada NOMÉS a aquestes claus (signed-by)
echo "deb [signed-by=/etc/apt/keyrings/opentofu.gpg,/etc/apt/keyrings/opentofu-repo.gpg] https://packages.opentofu.org/opentofu/tofu/any/ any main" | \
  sudo tee /etc/apt/sources.list.d/opentofu.list >/dev/null

sudo apt-get update
sudo apt-get install -y tofu
tofu version
```

!!! tip "signed-by"
    L'opció `signed-by` fa que APT només accepti paquets d'aquest repositori si estan signats amb aquestes
    claus concretes, i no amb qualsevol clau de confiança del sistema.

## AlmaLinux 10

Repositori RPM oficial (<https://opentofu.org/docs/intro/install/rpm/>). Crea `/etc/yum.repos.d/opentofu.repo`
copiant el bloc de la documentació oficial; ha de tenir `gpgcheck=1` i `sslverify=1`. Després:

```bash
sudo dnf install -y tofu
tofu version
```

Comprova que la verificació està activa:

```bash
grep -E 'gpgcheck|sslverify' /etc/yum.repos.d/opentofu.repo
```

## Windows 11 / Windows Server 2025

Amb **winget** (inclòs a Windows 11 i Windows Server 2025):

```powershell
winget install --exact --id=OpenTofu.Tofu
tofu -version
```

Si `tofu` no es troba, afegeix `%LOCALAPPDATA%\Microsoft\WinGet\Links` al `PATH`. També es pot fer servir
**Scoop** (`scoop install main/opentofu`).

!!! note "Sistemes de 32 bits"
    La sèrie 1.13 és la darrera amb binaris de 32 bits. Fes servir sempre la versió de 64 bits
    (`amd64` o `arm64`).

## Instal·lació manual amb verificació (qualsevol sistema)

Si no pots fer servir cap repositori, baixa el binari de les *releases* de GitHub i verifica'l **abans**
d'executar-lo:

```bash
V=1.13.11
curl -fsSLO https://github.com/opentofu/opentofu/releases/download/v${V}/tofu_${V}_linux_amd64.zip
curl -fsSLO https://github.com/opentofu/opentofu/releases/download/v${V}/tofu_${V}_SHA256SUMS
sha256sum --check --ignore-missing tofu_${V}_SHA256SUMS   # ha de dir: OK
unzip tofu_${V}_linux_amd64.zip tofu && sudo install -m 0755 tofu /usr/local/bin/tofu
```

Les *releases* també inclouen signatures de **cosign** i GPG per verificar que el fitxer de sumes és
autèntic. A la documentació oficial hi ha el procediment complet («Verify the binaries»).

## Diverses versions alhora: tenv

En projectes reals, cada repositori pot fixar una versió diferent. **tenv** gestiona diverses versions
d'OpenTofu i llegeix la versió requerida del fitxer `.opentofu-version`:

```bash
tenv tofu install 1.13.11
tenv tofu use 1.13.11
```

## Git i una clau SSH moderna

```bash
# Git
sudo apt-get install -y git          # Ubuntu
sudo dnf install -y git              # AlmaLinux
winget install --exact --id Git.Git  # Windows

# Clau Ed25519 protegida amb frase de pas (els exemples rebutgen les claus RSA)
ssh-keygen -t ed25519 -a 100 -C "alumne@aula"
cat ~/.ssh/id_ed25519.pub
```

Si tens una clau de seguretat FIDO2 (YubiKey, etc.), encara millor: `ssh-keygen -t ed25519-sk`.

## Comprovació final

```bash
tofu version          # OpenTofu v1.13.x
git --version
ssh-add -l            # la teva clau carregada a l'agent
```

## Exercicis

1. Instal·la OpenTofu en dos dels tres sistemes i compara la sortida de `tofu version`.
2. Fes la instal·lació manual en una carpeta temporal i modifica un byte del `.zip` (p. ex. amb
   `printf 'x' >> tofu_*.zip`). Què diu `sha256sum --check`? Per què és important?
3. Activa l'autocompleció: `tofu -install-autocomplete` i obre una terminal nova.

## Autoavaluació

??? question "Per què no és bona idea instal·lar OpenTofu amb `curl … | sudo bash` sense mirar el guió?"
    Perquè executes com a root un codi que no has llegit, baixat d'internet. Si el servidor o la connexió
    estiguessin compromesos, el guió podria fer qualsevol cosa. La documentació oficial recomana inspeccionar
    l'instal·lador abans d'executar-lo.

??? question "Què garanteix el fitxer `SHA256SUMS` i què NO garanteix per si sol?"
    Garanteix que el fitxer baixat és idèntic al que diu la llista (integritat). Per si sol no garanteix
    que la llista sigui autèntica: per això es comprova també la seva signatura (cosign o GPG).

??? question "Per què fem servir claus Ed25519 i no RSA?"
    Ed25519 és més moderna, ràpida i curta amb una seguretat equivalent o superior, i no té els problemes
    de configuració de les RSA curtes o amb SHA-1. El mòdul dels exemples rebutja directament les `ssh-rsa`.

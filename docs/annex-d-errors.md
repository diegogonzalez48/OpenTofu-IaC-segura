# Annex D · Errors freqüents

| Missatge (resumit) | Causa probable | Solució |
| --- | --- | --- |
| `Failed to query available provider packages` | Sense xarxa o el registre bloquejat pel proxy del centre | Comprova la connexió a `registry.opentofu.org`; configura `HTTPS_PROXY` |
| `Inconsistent dependency lock file` | Has canviat una restricció de versió | `tofu init -upgrade` i revisa el *diff* del `.terraform.lock.hcl` |
| `Error acquiring the state lock` | Una altra execució en marxa o una de penjada | Espera; si segur que no n'hi ha cap, `tofu force-unlock <ID>` |
| `ExpiredToken` / `InvalidClientTokenId` (AWS) | La sessió del Learner Lab ha caducat | *Start Lab* i torna a copiar les credencials |
| `UnauthorizedOperation` / `AccessDenied` (AWS) | El Learner Lab no permet aquell servei, tipus o regió | Consulta el Readme del laboratori; canvia de tipus o regió |
| `iam:CreateRole … not authorized` | Al Learner Lab no es poden crear rols | Fes servir `LabRole` / `LabInstanceProfile` |
| `401 Unauthorized` / `permission check failed` (Proxmox) | Token incorrecte o sense el privilegi necessari | Revisa `PROXMOX_VE_API_TOKEN` i el rol (`pveum user token permissions tofu@pve iac`) |
| `x509: certificate signed by unknown authority` | La CA del laboratori no és al teu equip | Instal·la la CA interna (millor que `insecure = true`) |
| `failed to open SSH client` (Proxmox, snippets) | Agent SSH sense clau o usuari sense accés | `ssh-add`; comprova `ssh tofu@pve01` |
| `content type 'import' not allowed` | El magatzem no té activat el contingut *Import* | Activa'l a *Datacenter → Storage* |
| La VM arrenca però no respon i el pla espera l'agent | `qemu-guest-agent` encara no ha arrencat o la xarxa és incorrecta | Mira la consola; revisa VLAN, passarel·la i DNS |
| `Kernel panic` / no arrenca AlmaLinux 10 | CPU sense x86-64-v3 amb la imatge estàndard | Fes servir la imatge `x86_64_v2` i el tipus de CPU `x86-64-v2-AES` |
| `Invalid value for variable` | Una validació ha rebutjat el valor | Llegeix l'`error_message`: et diu què s'espera |
| `Output refers to sensitive values` | Una sortida deriva d'un valor sensible | Marca-la `sensitive = true` (no facis servir `nonsensitive()` sense motiu) |
| `Ephemeral value not allowed` | Has posat un valor efímer en un lloc que es desa | Fes-lo servir només en atributs *write-only*, proveïdors o altres valors efímers |
| `decryption failed` | Frase de pas incorrecta o canvi de nom del `key_provider`/`method` | Recupera la frase o configura un `fallback` |
| `VBoxManage: error: … already exists` | Queda una màquina d'un intent anterior | `VBoxManage unregistervm <nom> --delete` i torna-hi |
| La VM de VirtualBox no rep la configuració | El CD no té l'etiqueta `CIDATA` o falta `meta-data` | Revisa `crea-vm.sh` i `consola.log` |

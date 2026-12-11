# Bibliografia oficial

Fonts primàries (documentació dels projectes i fabricants). Totes en anglès: llegir-les és part de l'aprenentatge.

## OpenTofu

- Documentació: <https://opentofu.org/docs/>
- Instal·lació: <https://opentofu.org/docs/intro/install/>
- Xifratge de l'estat i dels plans: <https://opentofu.org/docs/language/state/encryption/>
- Valors efímers: <https://opentofu.org/docs/language/ephemerality/>
- Proves (`tofu test`): <https://opentofu.org/docs/cli/commands/test/>
- Backend S3: <https://opentofu.org/docs/language/settings/backends/s3/>
- Fitxer de bloqueig de dependències: <https://opentofu.org/docs/language/files/dependency-lock/>
- Migració des de Terraform: <https://opentofu.org/docs/intro/migration/>
- Registre (cerca de proveïdors i mòduls): <https://search.opentofu.org/>
- Codi font i versions: <https://github.com/opentofu/opentofu/releases>
- Política de seguretat: <https://github.com/opentofu/opentofu/security/policy>
- Acció de GitHub: <https://github.com/opentofu/setup-opentofu>

## AWS i AWS Academy

- Proveïdor AWS: <https://search.opentofu.org/provider/hashicorp/aws/latest>
- AWS Academy: <https://aws.amazon.com/training/awsacademy/>
- IMDSv2: <https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/configuring-instance-metadata-service.html>
- Session Manager: <https://docs.aws.amazon.com/systems-manager/latest/userguide/session-manager.html>
- Seguretat d'Amazon S3: <https://docs.aws.amazon.com/AmazonS3/latest/userguide/security-best-practices.html>
- Imatges d'Ubuntu a AWS: <https://documentation.ubuntu.com/aws/aws-how-to/instances/find-ubuntu-images/>
- Imatges d'AlmaLinux a AWS: <https://wiki.almalinux.org/cloud/AWS.html>

## Proxmox VE

- Proveïdor `bpg/proxmox`: <https://search.opentofu.org/provider/bpg/proxmox/latest> i
  <https://github.com/bpg/terraform-provider-proxmox>
- Gestió d'usuaris i permisos: <https://pve.proxmox.com/wiki/User_Management>
- Tallafocs de Proxmox: <https://pve.proxmox.com/wiki/Firewall>
- Cloud-init a Proxmox: <https://pve.proxmox.com/wiki/Cloud-Init_Support>

## VirtualBox

- Manual de VirtualBox 7.2 (VBoxManage): <https://docs.oracle.com/en/virtualization/virtualbox/7.2/user/>
- Notes de versió: <https://docs.oracle.com/en/virtualization/virtualbox/7.2/relnotes/>

## Sistemes i imatges

- Ubuntu cloud images: <https://cloud-images.ubuntu.com/>
- AlmaLinux cloud images: <https://wiki.almalinux.org/cloud/Generic-cloud.html>
- cloud-init (NoCloud i mòduls): <https://cloudinit.readthedocs.io/>
- Windows Server 2025: <https://learn.microsoft.com/windows-server/get-started/whats-new-windows-server-2025>

## Seguretat i bones pràctiques

- CIS Benchmarks (AWS, Ubuntu, AlmaLinux, Windows): <https://www.cisecurity.org/cis-benchmarks>
- OWASP Infrastructure as Code Security Cheat Sheet:
  <https://cheatsheetseries.owasp.org/cheatsheets/Infrastructure_as_Code_Security_Cheat_Sheet.html>
- OpenSSF / SLSA (cadena de subministrament): <https://slsa.dev/>
- Seguretat de GitHub Actions: <https://docs.github.com/actions/security-for-github-actions/security-guides/security-hardening-for-github-actions>
- Trivy: <https://trivy.dev/>
- Checkov: <https://www.checkov.io/>
- TFLint: <https://github.com/terraform-linters/tflint>
- gitleaks: <https://github.com/gitleaks/gitleaks>

## Per continuar

- Certificació **HashiCorp Certified: Terraform Associate**: els conceptes són els mateixos que a OpenTofu.
- Llibre *Terraform: Up & Running* (Yevgeniy Brikman, O'Reilly): un clàssic; la major part s'aplica a OpenTofu.

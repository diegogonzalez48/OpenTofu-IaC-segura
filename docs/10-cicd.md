# 2.4 · Flux de treball i CI/CD

!!! abstract "Objectius"
    - Treballar amb branques i *pull requests*: cap canvi a la infraestructura sense revisió.
    - Muntar una canalització de GitHub Actions segura per a OpenTofu.
    - Conèixer les credencials sense secrets (OIDC) i la detecció de derives.

## El flux recomanat

```text
 branca ─► commit ─► pull request ─► CI: fmt · validate · test · Trivy · plan ─► revisió ─► merge ─► apply
```

1. Mai treballis directament a `main`. Protegeix la branca (*Settings → Branches*): PR obligatori, una
   revisió mínima i les comprovacions del CI en verd.
2. El CI publica el **pla** al PR perquè qui revisa vegi exactament què canviarà.
3. L'`apply` es fa des de `main` (o manualment), mai des d'una branca qualsevol.

## La canalització d'aquest repositori

El fitxer `.github/workflows/tofu.yml` comprova tots els exemples a cada canvi:

```yaml title=".github/workflows/tofu.yml (extracte)"
permissions: {}                     # per defecte, cap permís

jobs:
  format-i-proves:
    runs-on: ubuntu-26.04           # imatge LTS fixada
    permissions:
      contents: read                # només llegir el codi
    steps:
      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
        with:
          persist-credentials: false
      - uses: opentofu/setup-opentofu@a1320f892987e89d278cc92dc5adc984fb93aca4 # v2.0.2
        with:
          tofu_version: "1.13.11"
      - run: tofu fmt -check -recursive -diff exemples
      - run: tofu init -input=false && tofu test
        working-directory: exemples/moduls/cloud-init-segur
```

!!! info "🔒 Seguretat · Les regles d'or del CI"
    - **`permissions: {}`** a dalt i només el mínim a cada *job*.
    - **Actions fixades per SHA** (no per `@v2`): una etiqueta es pot moure; un SHA no.
    - **`persist-credentials: false`**: el token de Git no queda al disc del *runner*.
    - **Versions fixades** d'OpenTofu i del sistema del *runner*.
    - **Cap secret als PR de forks**: GitHub no els passa per defecte; no ho canviïs amb
      `pull_request_target` en un repositori públic.
    - **No `TF_LOG=DEBUG`** en registres públics: pot mostrar capçaleres i valors.

## Credencials al CI: millor sense secrets

En un compte d'AWS real, GitHub Actions es pot autenticar amb **OIDC**: AWS confia en el token que GitHub
emet per a aquell repositori i branca, i dona credencials temporals de pocs minuts. No hi ha cap clau desada
enlloc.

```yaml
permissions:
  id-token: write
  contents: read
steps:
  - uses: aws-actions/configure-aws-credentials@<sha> # vX
    with:
      role-to-assume: arn:aws:iam::123456789012:role/github-tofu-plan
      aws-region: us-east-1
```

!!! warning "AWS Academy no ho permet"
    El Learner Lab no deixa crear rols IAM ni proveïdors OIDC, i les credencials canvien a cada sessió.
    Per això, amb AWS Academy, el `plan` i l'`apply` es fan des del teu equip. L'OIDC l'expliquem perquè és
    el que trobaràs a l'empresa.

## Pla desat: el que reviso és el que s'aplica

```bash
tofu plan -out=canvis.tfplan     # es desa xifrat si tens encryption { plan { … } }
tofu show canvis.tfplan          # revisió
tofu apply canvis.tfplan         # aplica exactament això, sense recalcular
```

## Detecció de derives

Algú ha canviat alguna cosa a mà? Una execució programada ho detecta:

```bash
tofu plan -detailed-exitcode -lock=false
# codi de sortida 0 = cap canvi · 1 = error · 2 = hi ha diferències (deriva!)
```

Es pot programar al CI (`schedule:` setmanal) i obrir una *issue* quan el codi de sortida és 2.

## Exercicis

1. Fes un *fork* del repositori, crea una branca, trenca el format d'un `.tf` i obre un PR. Què diu el CI?
2. Afegeix al workflow un pas que executi Trivy sobre `exemples/10-aws-academy` (fixa l'action per SHA).
3. A AWS Academy, crea la infraestructura, canvia a mà la mida del disc d'una instància a la consola i
   executa `tofu plan -detailed-exitcode`. Quin codi retorna?

## Autoavaluació

??? question "Per què fixar una action per SHA i no per etiqueta?"
    Perquè l'etiqueta (`v2`) la pot moure qui controla el repositori de l'action, també un atacant que l'hagi
    compromès. El SHA identifica un commit concret i immutable.

??? question "Quin avantatge té OIDC respecte a desar una clau d'accés d'AWS als secrets de GitHub?"
    No hi ha cap secret de llarga durada que es pugui filtrar: les credencials són temporals, lligades al
    repositori i a la branca, i caduquen en minuts.

??? question "Què vol dir que `tofu plan -detailed-exitcode` retorni 2?"
    Que hi ha diferències entre el codi i la realitat: algú ha canviat la infraestructura fora d'OpenTofu o
    el codi té canvis pendents d'aplicar.

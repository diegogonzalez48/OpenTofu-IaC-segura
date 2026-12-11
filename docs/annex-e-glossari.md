# Annex E · Glossari

Atribut *write-only*
:   Argument d'un recurs que s'envia a l'API però no es desa mai al pla ni a l'estat (p. ex. `secret_string_wo`).

Backend
:   Lloc on es desa l'estat (local, S3, PostgreSQL…).

Bastionament (*hardening*)
:   Reduir la superfície d'atac d'un sistema: treure el que no cal i configurar de manera segura el que queda.

cloud-init
:   Estàndard per configurar una màquina a la primera arrencada a partir d'un fitxer `user-data`.

Declaratiu
:   Descriure el resultat desitjat, no els passos per arribar-hi.

Deriva (*drift*)
:   Diferència entre el que diu el codi (i l'estat) i el que hi ha realment.

Efímer (*ephemeral*)
:   Valor que només existeix durant l'execució i no es desa al pla ni a l'estat.

Estat (*state*)
:   Fitxer on OpenTofu anota què ha creat i amb quins identificadors. És confidencial.

Font de dades (`data`)
:   Bloc que llegeix informació externa sense gestionar-la (p. ex. la darrera AMI d'Ubuntu).

HCL
:   *HashiCorp Configuration Language*, el llenguatge dels fitxers `.tf`.

Idempotència
:   Aplicar el mateix codi diverses vegades dona el mateix resultat.

IMDSv2
:   Versió del servei de metadades d'EC2 que exigeix un token de sessió i protegeix contra SSRF.

Mòdul
:   Carpeta de fitxers `.tf` reutilitzable amb entrades i sortides.

NoCloud
:   Font de dades de cloud-init que llegeix la configuració d'un disc local amb l'etiqueta `CIDATA`.

OIDC
:   Protocol d'identitat que permet a un CI obtenir credencials temporals sense secrets desats.

Pla (*plan*)
:   Llista d'accions que OpenTofu farà per passar de l'estat actual al codi.

Proveïdor (*provider*)
:   Connector que tradueix els recursos d'HCL a crides a l'API d'una plataforma.

Recurs (`resource`)
:   Objecte d'infraestructura que OpenTofu crea, actualitza i destrueix.

Secure Boot
:   Funció d'UEFI que només deixa arrencar carregadors i nuclis signats.

Session Manager (SSM)
:   Servei d'AWS per obrir una terminal a una instància sense ports d'entrada ni claus SSH.

Token d'API amb `privsep`
:   Token de Proxmox amb privilegis propis, independents dels de l'usuari.

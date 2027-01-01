"""Genera els dibuixos del web.

    python3 eines/dibuixos/genera.py    ->  docs/assets/images/*.svg

Els SVG es desen al repositori: el web no carrega cap script ni cap CDN.
Per canviar un dibuix, edita aquest fitxer i torna'l a executar; no retoquis
els SVG a mà. L'estil (estil.py) és el mateix a tots els mòduls.
"""
from estil import *


def peces():
    d = Dibuix("opentofu-peces", 430, "El plànol, l'industrial i l'inventari",
        "Els fitxers .tf descriuen el que es vol. Tofu ho compara amb l'estat, que diu què ha creat, i parla amb cada plataforma a través d'un proveïdor.")
    d.full(80, 180, BLAU); d.text(80, 222, "*.tf", 15, BLAU, pes=700, mono=True); d.text(80, 241, "el que vols", 13, SUAU); d.bloc(260, 180, 150, 90, "tofu", "compara i decideix", c="t", ple=True, mida=20, mono=True); d.linia([(110, 180), (181, 180)], BLAU, 3, fletxa=True)
    d.disc(260, 302, 130, 58, "v"); d.text(344, 298, "terraform.tfstate", 14, VERMELL, "start", 700, True); d.text(344, 317, "el que ja ha creat", 13, SUAU, "start"); d.linia([(260, 228), (260, 270)], VERMELL, 3, doble=True)
    for y, n, a, r in ((96, "aws", "API d'AWS", "EC2, VPC, S3"), (180, "proxmox", "API de PVE", "màquines, discos"), (264, "local", "disc", "fitxers")): d.linia([(338, 180 + (y - 180) * .3), (416, y if y < 250 else 240)], LILA, 2.6, fletxa=True) if y < 250 else d.linia([(338, 205), (416, 244)], LILA, 2.6, fletxa=True); yy = y if y < 250 else 250; d.caixa(420, yy - 27, 148, 54, LILA_C, LILA, 8, 1.7); d.text(494, yy - 4, "proveïdor " + n, 14, LILA, pes=700); d.text(494, yy + 15, a, 13); d.linia([(570, yy), (606, yy)], LILA, 2.6, fletxa=True); d.caixa(610, yy - 27, 162, 54, GRIS_C, SUAU, 8, 1.7); d.text(691, yy + 5, r, 14, pes=600)
    d.nota(348, "L'estat porta contrasenyes i adreces en clar: no va mai a Git, i val la pena xifrar-lo.", "Si l'estat es perd, tofu no sap què havia fet i ho voldria tornar a crear.")
    return d


def cicle():
    d = Dibuix("cicle-opentofu", 370, "Entre el pla i l'aplicació, una persona",
        "S'escriuen els fitxers, init prepara els proveïdors, plan diu què farà, algú ho revisa, apply ho fa i destroy ho desfà. Init i plan no creen res.")
    xs = d.cadena(112, (("b", "Escriure", "*.tf"), ("g", "init", "prepara"), ("l", "plan", "què farà?"), ("o", "REVISAR", "una persona"), ("t", "apply", "ho fa"), ("v", "destroy", "ho desfà")), 70, 28, 772, 20)
    d.linia([(xs[4], 148), (xs[4], 176), (xs[0], 176), (xs[0], 150)], SUAU, 2.4, "6 4", True); d.text(330, 194, "canvies una línia i tornes a començar", 13, SUAU)
    for x, t, s, c in ((28, "+ crear", "nou", "t"), (216, "~ modificar", "es canvia en marxa", "o"), (404, "-/+ substituir", "esborra i en fa un altre!", "v"), (592, "- destruir", "desapareix", "v")): d.caixa(x, 212, 180, 56, C[c][1], C[c][0], 8, 1.7); d.text(x + 90, 236, t, 15, C[c][0], pes=700, mono=True); d.text(x + 90, 257, s, 13)
    d.nota(284, "Busca «-/+» i «-» a cada pla: en una base de dades, substituir vol dir perdre-ho tot.", "Desa el pla amb -out i aplica aquell fitxer: així es fa exactament el que s'ha revisat.")
    return d


def aws():
    d = Dibuix("aws-infra", 420, "Cap port obert, i tot i així s'administren",
        "Una VPC 10.60.0.0/16 amb una subxarxa pública i tres màquines. El grup de seguretat no deixa entrar res. L'administració es fa amb Session Manager, perquè són les màquines les que surten a buscar-lo.")
    d.nuvol(400, 92); d.text(398, 98, "Internet", 13, pes=600); d.zona(28, 156, 744, 190, "VPC · 10.60.0.0/16", "t"); d.zona(48, 190, 704, 138, "Subxarxa pública · 10.60.1.0/24", "b"); d.etiqueta(400, 156, "Internet Gateway", TEAL, FONS, 14)
    for x, n, s in ((150, "ubu01", "Ubuntu 26.04"), (400, "alma01", "AlmaLinux 10"), (650, "ws2025", "opcional")): d.servidor(x, 252, BLAU); d.text(x, 296, n, 15, pes=700); d.text(x, 314, s, 13, SUAU)
    d.linia([(340, 120), (340, 142)], VERMELL, 2.8, "5 4"); d.creu(322, 132); d.text(302, 137, "entrada: res", 14, VERMELL, "end", 700); d.linia([(460, 146), (460, 118)], TEAL, 3, fletxa=True); d.text(476, 137, "sortida: 80 i 443", 14, TEAL, "start", 700)
    d.nota(358, "Session Manager: la màquina surt a buscar les ordres. No cal SSH, ni clau, ni el port 22.")
    return d


desa(peces, cicle, aws)

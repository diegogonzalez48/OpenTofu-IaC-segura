#!/usr/bin/env bash
# Crea una màquina VirtualBox a partir d'una imatge cloud i un CD NoCloud (cloud-init).
# Requisits a l'amfitrió (Ubuntu 26.04): virtualbox, qemu-utils, xorriso
set -euo pipefail
: "${VBOX:?}" "${NOM:?}" "${CARPETA:?}" "${IMATGE:?}" "${OSTYPE:?}" "${CPUS:?}" "${MEMORIA:?}" "${DISC_GB:?}" "${PORT_SSH:?}"

DIR="${CARPETA}/${NOM}"
DISC="${DIR}/${NOM}.vdi"
SEED="${DIR}/seed.iso"

for eina in "$VBOX" qemu-img xorriso; do
  command -v "$eina" >/dev/null || { echo "Falta l'eina: $eina" >&2; exit 1; }
done

if "$VBOX" showvminfo "$NOM" >/dev/null 2>&1; then
  echo "La màquina $NOM ja existeix; no es toca." >&2
  exit 1
fi

mkdir -p "$DIR"

# Disc: còpia de la imatge base en format VDI, ampliada a la mida demanada.
qemu-img convert -O vdi "$IMATGE" "$DISC"
"$VBOX" modifymedium disk "$DISC" --resize $((DISC_GB * 1024))

# CD de configuració (etiqueta CIDATA = font NoCloud de cloud-init).
xorriso -as genisoimage -output "$SEED" -volid CIDATA -joliet -rock \
  "${DIR}/seed/user-data" "${DIR}/seed/meta-data"

"$VBOX" createvm --name "$NOM" --ostype "$OSTYPE" --basefolder "$CARPETA" --register

# Superfície d'atac mínima: sense àudio, USB, porta-retalls ni arrossegar i deixar.
# NAT amb reenviament de port lligat NOMÉS a 127.0.0.1 (no s'exposa a la xarxa de l'aula).
"$VBOX" modifyvm "$NOM" \
  --cpus "$CPUS" --memory "$MEMORIA" \
  --audio-enabled off --usb-ohci off --usb-ehci off --usb-xhci off \
  --clipboard-mode disabled --drag-and-drop disabled \
  --nic1 nat --natpf1 "ssh,tcp,127.0.0.1,${PORT_SSH},,22" \
  --uart1 0x3F8 4 --uart-mode1 file "${DIR}/consola.log"

"$VBOX" storagectl "$NOM" --name SATA --add sata --controller IntelAhci --portcount 2
"$VBOX" storageattach "$NOM" --storagectl SATA --port 0 --device 0 --type hdd --medium "$DISC"
"$VBOX" storageattach "$NOM" --storagectl SATA --port 1 --device 0 --type dvddrive --medium "$SEED"

"$VBOX" startvm "$NOM" --type headless
echo "Màquina $NOM arrencada. Registre de la consola: ${DIR}/consola.log"

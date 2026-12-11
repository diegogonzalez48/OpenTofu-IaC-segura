#!/usr/bin/env bash
# Atura i esborra la màquina i tots els seus discs.
set -euo pipefail
: "${VBOX:?}" "${NOM:?}" "${CARPETA:?}"

if "$VBOX" showvminfo "$NOM" >/dev/null 2>&1; then
  "$VBOX" controlvm "$NOM" poweroff 2>/dev/null || true
  sleep 3
  "$VBOX" unregistervm "$NOM" --delete
fi

rm -f -- "${CARPETA:?}/${NOM:?}/seed.iso" "${CARPETA:?}/${NOM:?}/consola.log"
echo "Màquina $NOM eliminada."

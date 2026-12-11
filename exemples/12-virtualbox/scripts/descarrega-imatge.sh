#!/usr/bin/env bash
# Baixa una imatge per HTTPS i la verifica amb sha256 abans de fer-la servir.
set -euo pipefail
: "${URL:?}" "${SHA256:?}" "${DESTI:?}"

mkdir -p "$(dirname "$DESTI")"

if [[ -f "$DESTI" ]] && echo "${SHA256}  ${DESTI}" | sha256sum --check --status; then
  echo "Imatge ja present i verificada: $DESTI"
  exit 0
fi

TMP="$(mktemp "${DESTI}.XXXXXX")"
trap 'rm -f -- "${TMP:?}"' EXIT

# --proto =https: no accepta redireccions a HTTP en clar.
curl --fail --location --proto '=https' --tlsv1.2 --output "$TMP" "$URL"

if ! echo "${SHA256}  ${TMP}" | sha256sum --check --status; then
  echo "ERROR: la suma sha256 no coincideix. Imatge rebutjada." >&2
  exit 1
fi

mv -- "$TMP" "$DESTI"
trap - EXIT
echo "Imatge verificada: $DESTI"

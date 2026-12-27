#!/usr/bin/env bash
# Descarga gitleaks, comprueba su SHA-256 y lo ejecuta con los argumentos recibidos.
set -euo pipefail
ver=8.30.1
suma=551f6fc83ea457d62a0d98237cbad105af8d557003051f41f3e7ca7b3f2470eb
archivo="gitleaks_${ver}_linux_x64.tar.gz"
dir=$(mktemp -d)
curl -fsSL --retry 3 --retry-all-errors -o "${dir}/${archivo}" \
  "https://github.com/gitleaks/gitleaks/releases/download/v${ver}/${archivo}"
echo "${suma}  ${dir}/${archivo}" | sha256sum -c -
tar -C "$dir" -xzf "${dir}/${archivo}" gitleaks
"${dir}/gitleaks" "$@" --redact --no-banner --verbose

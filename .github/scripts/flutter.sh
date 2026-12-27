#!/usr/bin/env bash
# Descarga la versión de Flutter del workflow, comprueba su SHA-256 y la deja en el PATH.
set -euo pipefail
archivo="${RUNNER_TEMP}/flutter.tar.xz"
curl -fsSL --retry 3 --retry-all-errors -o "$archivo" \
  "https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_${FLUTTER_VERSION}-stable.tar.xz"
echo "${FLUTTER_SHA256}  ${archivo}" | sha256sum -c -
tar -C "$RUNNER_TEMP" -xf "$archivo"
rm "$archivo"
echo "${RUNNER_TEMP}/flutter/bin" >> "$GITHUB_PATH"
"${RUNNER_TEMP}/flutter/bin/flutter" --version

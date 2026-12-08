#!/usr/bin/env bash
# Run the upstream Liquorix binary package build, then optionally build
# separate nvdriver artifacts while its exact configured build tree still exists.
set -euo pipefail

bash /liquorix-package/scripts/debian/container_build-binary.sh "$@"

if [[ "${NVDRIVER_BUILD:-0}" == "1" ]]; then
  if ! bash /liquorix-integration/scripts/debian/build-nvdriver-in-container.sh; then
    printf 'WARNING: optional nvdriver artifact was not produced; completed Liquorix binary packages are retained.\n' >&2
  fi
fi

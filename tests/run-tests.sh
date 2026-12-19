#!/usr/bin/env bash
# Lightweight, offline checks for maintained shell build tooling.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "${ROOT}"

checked=0
while IFS= read -r -d '' script; do
  bash -n "${script}"
  checked=$((checked + 1))
done < <(find scripts packaging -type f -name '*.sh' -print0 2>/dev/null)

if [[ "${checked}" -eq 0 ]]; then
  echo "No maintained shell scripts were found under scripts/ or packaging/." >&2
  exit 1
fi

echo "Shell syntax checks passed for ${checked} maintained scripts."

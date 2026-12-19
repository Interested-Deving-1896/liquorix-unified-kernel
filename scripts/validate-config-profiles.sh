#!/usr/bin/env bash
# Validate the repository's checked-in Linux kernel configuration fragments.
# This is an offline structural check, not a substitute for Kconfig resolution.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONFIG_ROOT="${ROOT}/configs"

if [[ ! -d "${CONFIG_ROOT}" ]]; then
  echo "Missing config directory: ${CONFIG_ROOT}" >&2
  exit 1
fi

checked=0
while IFS= read -r -d '' config; do
  if [[ ! -s "${config}" ]]; then
    echo "Empty kernel config fragment: ${config#${ROOT}/}" >&2
    exit 1
  fi
  if ! grep -Eq '^(CONFIG_[A-Z0-9_]+=|# CONFIG_[A-Z0-9_]+ is not set)' "${config}"; then
    echo "No kernel CONFIG_ entries found: ${config#${ROOT}/}" >&2
    exit 1
  fi
  checked=$((checked + 1))
done < <(find "${CONFIG_ROOT}" -type f \( -name config -o -name 'config.*' \) -print0)

if [[ "${checked}" -eq 0 ]]; then
  echo "No kernel config fragments found under configs/." >&2
  exit 1
fi

echo "Validated ${checked} kernel config fragments (structural checks only)."

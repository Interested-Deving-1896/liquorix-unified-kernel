#!/usr/bin/env bash
# Discover exact Debian kernel source/output pairs inside the binary-build container.
# This helper only builds a separate nvdriver artifact; it never installs modules.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
BUILD_ROOT="${LIQUORIX_BUILD_ROOT:-/build}"
NVDRIVER_HELPER="${NVDRIVER_HELPER:-${ROOT}/scripts/build-nvdriver.sh}"
NVDRIVER_REF="${NVDRIVER_REF:-5879d3b33b13a10df22b403927027ca7c19111af}"
NVDRIVER_DIR="${NVDRIVER_DIR:-${ROOT}/.cache/nvdriver}"
NVDRIVER_ARTIFACT_DIR="${NVDRIVER_ARTIFACT_DIR:-${ROOT}/artifacts/nvdriver}"

fail() { printf 'ERROR: %s\n' "$*" >&2; return 1; }
warn() { printf 'WARNING: %s\n' "$*" >&2; }

[[ -d "$BUILD_ROOT" ]] || { fail "Liquorix build root not found: $BUILD_ROOT"; exit 1; }
[[ -f "$NVDRIVER_HELPER" ]] || { fail "nvdriver helper not found: $NVDRIVER_HELPER"; exit 1; }

shopt -s nullglob
package_dirs=("$BUILD_ROOT"/linux-liquorix-*)
output_count=0
failure_count=0

for package_dir in "${package_dirs[@]}"; do
  build_root="$package_dir/debian/build"
  [[ -d "$build_root" ]] || continue
  source_dirs=("$build_root"/source_*)
  output_dirs=("$build_root"/build_*)

  for output_dir in "${output_dirs[@]}"; do
    [[ -d "$output_dir" ]] || continue
    output_count=$((output_count + 1))
    output_name="${output_dir##*/}"
    matching_sources=()

    for source_dir in "${source_dirs[@]}"; do
      [[ -d "$source_dir" ]] || continue
      feature_set="${source_dir##*/source_}"
      if [[ "$output_name" == *"_${feature_set}_"* ]]; then
        matching_sources+=("$source_dir")
      fi
    done

    if [[ "${#matching_sources[@]}" -ne 1 ]]; then
      warn "Cannot map $output_name to exactly one Debian source_<featureset> directory"
      failure_count=$((failure_count + 1))
      continue
    fi

    kernel_sources="${matching_sources[0]}"
    if [[ ! -f "$output_dir/.config" || ! -f "$output_dir/Module.symvers" || ! -f "$output_dir/.kernelvariables" ]]; then
      warn "Skipping $output_name: .config, Module.symvers, or .kernelvariables is missing"
      failure_count=$((failure_count + 1))
      continue
    fi

    mapfile -t kernel_arches < <(sed -n 's/^override ARCH = //p' "$output_dir/.kernelvariables")
    if [[ "${#kernel_arches[@]}" -ne 1 ]]; then
      warn "Skipping $output_name: expected exactly one kernel ARCH in .kernelvariables"
      failure_count=$((failure_count + 1))
      continue
    fi
    kernel_arch="${kernel_arches[0]}"
    if [[ "$kernel_arch" != "x86" && "$kernel_arch" != "arm64" ]]; then
      warn "Skipping $output_name: nvdriver adapter does not support kernel ARCH '$kernel_arch'"
      failure_count=$((failure_count + 1))
      continue
    fi
    if [[ ! -f "$kernel_sources/Makefile" ]]; then
      warn "Skipping $output_name: mapped source tree has no top-level Makefile"
      failure_count=$((failure_count + 1))
      continue
    fi

    printf 'Optional nvdriver build: %s (%s)\n' "$output_name" "$kernel_arch"
    if env \
      KERNEL_SOURCES="$kernel_sources" \
      KERNEL_OUTPUT="$output_dir" \
      KERNEL_ARCH="$kernel_arch" \
      NVDRIVER_REF="$NVDRIVER_REF" \
      NVDRIVER_DIR="$NVDRIVER_DIR" \
      NVDRIVER_ARTIFACT_DIR="$NVDRIVER_ARTIFACT_DIR" \
      bash "$NVDRIVER_HELPER"; then
      printf 'Optional nvdriver artifact completed for %s\n' "$output_name"
    else
      warn "nvdriver build failed for $output_name; completed kernel packages are retained"
      failure_count=$((failure_count + 1))
    fi
  done
done

if [[ "$output_count" -eq 0 ]]; then
  fail "No Debian build_<arch>_<featureset>_<flavour> outputs found under $BUILD_ROOT"
  exit 1
fi
if [[ "$failure_count" -ne 0 ]]; then
  fail "$failure_count optional nvdriver build mapping/build step(s) did not complete"
  exit 1
fi

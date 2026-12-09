#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT

PACKAGE="$TMP/build/linux-liquorix-fixture"
BUILD="$PACKAGE/debian/build"
SOURCES="$BUILD/source_none"
OUTPUT="$BUILD/build_amd64_none_liquorix-amd64"
mkdir -p "$SOURCES" "$OUTPUT"
cat > "$SOURCES/Makefile" <<'MAKE'
.PHONY: kernelrelease
kernelrelease:
	@printf '%s\n' 'fixture-kernel'
MAKE
printf 'CONFIG_MODULES=y\n' > "$OUTPUT/.config"
printf 'fixture symvers\n' > "$OUTPUT/Module.symvers"
printf 'override ARCH = x86\n' > "$OUTPUT/.kernelvariables"

cat > "$TMP/helper.sh" <<'HELPER'
#!/usr/bin/env bash
set -euo pipefail
printf '%s\n' "$KERNEL_SOURCES" "$KERNEL_OUTPUT" "$KERNEL_ARCH" "$NVDRIVER_REF" "$NVDRIVER_ARTIFACT_DIR" > "$CAPTURE"
HELPER
chmod +x "$TMP/helper.sh"

CAPTURE="$TMP/capture" \
LIQUORIX_BUILD_ROOT="$TMP/build" \
NVDRIVER_HELPER="$TMP/helper.sh" \
NVDRIVER_ARTIFACT_DIR="$TMP/artifacts/nvdriver" \
NVDRIVER_REF=5879d3b33b13a10df22b403927027ca7c19111af \
bash "$ROOT/scripts/debian/build-nvdriver-in-container.sh"

mapfile -t captured < "$TMP/capture"
[[ "${captured[0]}" == "$SOURCES" ]]
[[ "${captured[1]}" == "$OUTPUT" ]]
[[ "${captured[2]}" == "x86" ]]
[[ "${captured[3]}" == "5879d3b33b13a10df22b403927027ca7c19111af" ]]
[[ "${captured[4]}" == "$TMP/artifacts/nvdriver" ]]

printf 'unsupported-arch\n' > "$OUTPUT/.kernelvariables"
if CAPTURE="$TMP/should-not-exist" LIQUORIX_BUILD_ROOT="$TMP/build" NVDRIVER_HELPER="$TMP/helper.sh" bash "$ROOT/scripts/debian/build-nvdriver-in-container.sh" >/dev/null 2>&1; then
  echo "Unsupported kernel ARCH unexpectedly accepted" >&2
  exit 1
fi
[[ ! -e "$TMP/should-not-exist" ]]
echo "Liquorix in-container nvdriver handoff fixture passed."
